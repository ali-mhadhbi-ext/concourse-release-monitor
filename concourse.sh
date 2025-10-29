#!/bin/bash

# Script to launch and manage Concourse with Docker Compose

set -e

function ensure_local_docker_host() {
    # If DOCKER_HOST points to a remote host (ssh://), force using the local Docker socket
    if [ -n "${DOCKER_HOST:-}" ] && [[ "$DOCKER_HOST" == ssh://* ]]; then
        print_warning "DOCKER_HOST=$DOCKER_HOST détecté, bascule sur le socket local pour Concourse"
        export DOCKER_HOST="unix:///var/run/docker.sock"
        unset DOCKER_TLS_VERIFY
        unset DOCKER_CERT_PATH
    fi
}

COMPOSE_FILE="docker-compose.yml"
CONCOURSE_URL="http://localhost:8085"

# Colors for messages
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

function print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

function print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

function print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

function print_error() {
    echo -e "${RED}❌ $1${NC}"
}

function check_docker() {
    ensure_local_docker_host

    if ! command -v docker &> /dev/null; then
        print_error "Docker n'est pas installé ou n'est pas dans le PATH"
        exit 1
    fi

    if ! command -v docker-compose &> /dev/null; then
        print_error "Docker Compose n'est pas installé ou n'est pas dans le PATH"
        exit 1
    fi

    if ! docker info &> /dev/null; then
        print_error "Docker daemon n'est pas en cours d'exécution"
        exit 1
    fi
}

function start_concourse() {
    print_info "Démarrage de Concourse..."
    
    # Check Docker availability
    check_docker
    
    # Start services
    /usr/local/bin/docker-compose -f $COMPOSE_FILE up -d
    
    print_success "Concourse est en cours de démarrage..."
    print_info "Attente que les services soient prêts..."
    
    # Wait for Concourse to be ready
    local max_attempts=30
    local attempt=1
    
    while [ $attempt -le $max_attempts ]; do
        if curl -s -f $CONCOURSE_URL/api/v1/info > /dev/null 2>&1; then
            print_success "Concourse est prêt !"
            print_info "Interface web disponible à : $CONCOURSE_URL"
            print_info "Identifiants : admin / admin"
            return 0
        fi
        
        echo -n "."
        sleep 2
        ((attempt++))
    done
    
    print_warning "Concourse met du temps à démarrer. Vérifiez les logs avec : $0 logs"
}

function stop_concourse() {
    print_info "Arrêt de Concourse..."
    /usr/local/bin/docker-compose -f $COMPOSE_FILE down
    print_success "Concourse arrêté"
}

function restart_concourse() {
    print_info "Redémarrage de Concourse..."
    stop_concourse
    start_concourse
}

function show_status() {
    print_info "État des services Concourse :"
    /usr/local/bin/docker-compose -f $COMPOSE_FILE ps
}

function show_logs() {
    local service=${1:-concourse}
    print_info "Logs du service $service :"
    docker-compose -f $COMPOSE_FILE logs -f $service
}

function cleanup() {
    print_warning "Nettoyage complet (suppression des données) :"
    read -p "Êtes-vous sûr ? Tapez 'yes' pour confirmer : " confirmation
    
    if [ "$confirmation" = "yes" ]; then
        docker-compose -f $COMPOSE_FILE down -v --remove-orphans
        docker system prune -f
        print_success "Nettoyage terminé"
    else
        print_info "Nettoyage annulé"
    fi
}

function install_fly() {
    print_info "Installation de fly CLI..."
    
    # Detect architecture
    ARCH=$(uname -m)
    case $ARCH in
        x86_64) FLY_ARCH="amd64" ;;
        aarch64|arm64) FLY_ARCH="arm64" ;;
        *) print_error "Architecture non supportée : $ARCH"; exit 1 ;;
    esac
    
    # Download fly CLI
    curl -L "${CONCOURSE_URL}/api/v1/cli?arch=${FLY_ARCH}&platform=linux" -o fly
    chmod +x fly
    
    # Install system-wide if possible, otherwise locally
    if sudo mv fly /usr/local/bin/ 2>/dev/null; then
        print_success "Fly CLI installé dans /usr/local/bin/"
    else
        print_warning "Installation en mode local (répertoire actuel)"
        print_info "Ajoutez './fly' avant les commandes fly ou ajoutez le répertoire au PATH"
    fi
}

function open_web() {
    print_info "Ouverture de l'interface web..."
    if command -v xdg-open &> /dev/null; then
        xdg-open $CONCOURSE_URL
    elif command -v open &> /dev/null; then
        open $CONCOURSE_URL
    else
        print_info "Ouvrez manuellement : $CONCOURSE_URL"
    fi
}

function show_help() {
    echo "🚀 Script de gestion Concourse CI"
    echo ""
    echo "Usage: $0 <commande>"
    echo ""
    echo "Commandes disponibles :"
    echo "  start      Démarrer Concourse"
    echo "  stop       Arrêter Concourse"
    echo "  restart    Redémarrer Concourse"
    echo "  status     Afficher l'état des services"
    echo "  logs       Afficher les logs (optionnel: nom du service)"
    echo "  cleanup    Nettoyer complètement (SUPPRIME LES DONNÉES)"
    echo "  install    Installer fly CLI"
    echo "  web        Ouvrir l'interface web"
    echo "  help       Afficher cette aide"
    echo ""
    if [ -n "${DOCKER_HOST:-}" ] && [[ "$DOCKER_HOST" == ssh://* ]]; then
        echo "ℹ️  DOCKER_HOST détecté: $DOCKER_HOST (le script forcera le socket local)"
        echo ""
    fi
    echo "Exemples :"
    echo "  $0 start                 # Démarrer Concourse"
    echo "  $0 logs concourse        # Voir les logs du service concourse"
    echo "  $0 logs concourse-db     # Voir les logs de la base de données"
}

# Argument parsing
case "${1:-help}" in
    "start")
        start_concourse
        ;;
    "stop")
        stop_concourse
        ;;
    "restart")
        restart_concourse
        ;;
    "status")
        show_status
        ;;
    "logs")
        show_logs $2
        ;;
    "cleanup")
        cleanup
        ;;
    "install")
        install_fly
        ;;
    "web")
        open_web
        ;;
    "help"|*)
        show_help
        ;;
esac