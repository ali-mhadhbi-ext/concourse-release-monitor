# Démarrage Rapide - Concourse CI

## Installation en 5 minutes ⚡

### 1. Prérequis
```bash
# Vérifier Docker
docker --version && docker-compose --version
```

### 2. Démarrer Concourse
```bash
# Cloner/télécharger les fichiers
# Puis :
chmod +x concourse.sh
./concourse.sh start
```

### 3. Installer fly CLI
```bash
./concourse.sh install
```

### 4. Se connecter
```bash
fly -t local login -c http://localhost:8085 -u admin -p admin
```

### 5. Déployer un pipeline d'exemple
```bash
fly -t local set-pipeline -p hello-world -c pipeline-example.yml
fly -t local unpause-pipeline -p hello-world
```

## Accès rapide

- **Interface Web** : http://localhost:8085
- **Identifiants** : admin / admin
- **CLI Target** : `local`

## Commandes essentielles

```bash
# Gestion des services
./concourse.sh start|stop|restart|status

# Gestion des pipelines
fly -t local pipelines
fly -t local trigger-job -j pipeline/job

# Monitoring
./concourse.sh logs
fly -t local builds
```

## Aide

```bash
./concourse.sh help
fly --help
```