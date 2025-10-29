# Guide d'Installation Concourse CI 🚀

Ce guide vous accompagne pas à pas pour installer et configurer Concourse CI avec Docker Compose et fly CLI.

## 📋 Prérequis

Avant de commencer, assurez-vous d'avoir :
- **Docker** installé et en cours d'exécution
- **Docker Compose** installé
- **curl** pour télécharger fly CLI
- Accès administrateur (pour l'installation globale de fly)

### Vérification des prérequis

```bash
# Vérifier Docker
docker --version
docker info

# Vérifier Docker Compose
docker-compose --version

# Vérifier curl
curl --version
```

## 🐳 Installation de Concourse avec Docker Compose

### 1. Cloner ou créer le projet

```bash
mkdir concourse-project
cd concourse-project
```

### 2. Fichiers de configuration

Le projet contient deux fichiers principaux :

- **`docker-compose.yml`** : Configuration des services Concourse
- **`concourse.sh`** : Script de gestion automatisé

### 3. Architecture des services

```
┌─────────────────┐    ┌─────────────────┐
│   Concourse     │    │   PostgreSQL    │
│   Web + Worker  │────│   Database      │
│   Port: 8085    │    │   Port: 5432    │
└─────────────────┘    └─────────────────┘
```

## 🚀 Démarrage rapide

### Méthode 1 : Avec le script automatisé (Recommandé)

```bash
# Rendre le script exécutable
chmod +x concourse.sh

# Démarrer Concourse
./concourse.sh start

# Installer fly CLI
./concourse.sh install
```

### Méthode 2 : Commandes Docker Compose directes

```bash
# Démarrer les services
docker-compose up -d

# Vérifier l'état
docker-compose ps

# Voir les logs
docker-compose logs -f concourse
```

## 🎯 Installation de Fly CLI

### Installation automatique

```bash
./concourse.sh install
```

### Installation manuelle

```bash
# Télécharger fly CLI depuis Concourse
curl -L "http://localhost:8085/api/v1/cli?arch=amd64&platform=linux" -o fly

# Rendre exécutable
chmod +x fly

# Installer globalement
sudo mv fly /usr/local/bin/

# Vérifier l'installation
fly --version
```

## 🔐 Configuration initiale

### Se connecter à Concourse

```bash
# Connexion avec fly CLI
fly -t local login -c http://localhost:8085 -u admin -p admin

# Vérifier la connexion
fly -t local status
```

### Identifiants par défaut

- **URL** : http://localhost:8085
- **Utilisateur** : `admin`
- **Mot de passe** : `admin`

## 📊 Utilisation du script de gestion

Le script `concourse.sh` fournit une interface simple pour gérer Concourse :

```bash
# Afficher l'aide
./concourse.sh help

# Commandes disponibles
./concourse.sh start      # Démarrer Concourse
./concourse.sh stop       # Arrêter Concourse
./concourse.sh restart    # Redémarrer Concourse
./concourse.sh status     # Afficher l'état des services
./concourse.sh logs       # Afficher les logs
./concourse.sh install    # Installer fly CLI
./concourse.sh web        # Ouvrir l'interface web
./concourse.sh cleanup    # Nettoyer complètement
```

### Exemples d'utilisation

```bash
# Démarrer et surveiller
./concourse.sh start
./concourse.sh status

# Voir les logs en temps réel
./concourse.sh logs concourse

# Ouvrir l'interface web
./concourse.sh web

# Arrêt propre
./concourse.sh stop
```

## 🛠️ Commandes Fly CLI essentielles

### Gestion des pipelines

```bash
# Lister les pipelines
fly -t local pipelines

# Déployer un pipeline
fly -t local set-pipeline -p mon-pipeline -c pipeline.yml

# Activer un pipeline
fly -t local unpause-pipeline -p mon-pipeline

# Déclencher un job
fly -t local trigger-job -j mon-pipeline/mon-job

# Surveiller un build
fly -t local watch -j mon-pipeline/mon-job
```

### Gestion des workers

```bash
# Lister les workers
fly -t local workers

# Voir les conteneurs actifs
fly -t local containers

# Voir les volumes
fly -t local volumes
```

### Gestion des builds

```bash
# Lister les builds récents
fly -t local builds

# Voir les détails d'un build
fly -t local builds -j mon-pipeline/mon-job

# Annuler un build
fly -t local abort-build -j mon-pipeline/mon-job -b <build-number>
```

### Logs et monitoring

```bash
# Logs en temps réel
docker-compose logs -f

# Logs d'un service spécifique
docker-compose logs -f concourse
docker-compose logs -f concourse-db

# État des conteneurs
docker-compose ps

# Utilisation des ressources
docker stats
```

## 📝 Configuration avancée

### Variables d'environnement utiles

Dans `docker-compose.yml`, vous pouvez modifier :

```yaml
environment:
  # URL externe
  CONCOURSE_EXTERNAL_URL: http://localhost:8085
  
  # Utilisateurs locaux
  CONCOURSE_ADD_LOCAL_USER: admin:admin,user:password
  
  # Configuration des workers
  CONCOURSE_WORKER_RUNTIME: containerd
  CONCOURSE_WORKER_CONTAINERD_DNS_SERVER: "8.8.8.8"
  
  # Sécurité
  CONCOURSE_X_FRAME_OPTIONS: allow
  CONCOURSE_CONTENT_SECURITY_POLICY: "*"
```

### Persistence des données

Les données sont automatiquement persistées dans des volumes Docker :
- `concourse-db` : Base de données PostgreSQL
- `concourse-keys` : Clés de sécurité Concourse


## 🌐 Ressources utiles

- **Documentation officielle** : https://concourse-ci.org/
- **Tutoriels** : https://concoursetutorial.com/
- **Exemples de pipelines** : https://github.com/concourse/examples
- **Resource types** : https://resource-types.concourse-ci.org/

