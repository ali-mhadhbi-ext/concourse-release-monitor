# Pipeline release-monitor (external-secrets)

Ce document explique comment déployer et exécuter le pipeline `pipeline-release-monitor.yml` dans Concourse CI. Le pipeline vérifie toutes les 15 minutes la dernière release GitHub du repo `ali-mhadhbi-ext/external-secrets` et:
- enregistre des métadonnées de la release,
- vérifie si l'image Docker correspondante existe déjà sur Docker Hub,
- si le tag n'existe pas, construit le binaire Go, construit l'image, et la pousse sur Docker Hub avec deux tags: le tag de la release et `latest`.

## Prérequis
- Docker + Docker Compose opérationnels
- Concourse lancé en local (via `docker-compose` fourni)
- Fly CLI installé
- Un compte Docker Hub et un token GitHub

## Démarrer Concourse
Deux options:

- Avec le script utilitaire (recommandé)
```bash
./concourse.sh start
```
- Ou directement avec Docker Compose
```bash
docker-compose up -d
```
Interface web: http://localhost:8085 (admin / admin)

## Installer et se connecter avec Fly
Si nécessaire, installez fly (le script télécharge la bonne version depuis Concourse):
```bash
./concourse.sh install
```

Connexion au target local (alias: `local`):
```bash
fly -t local login -c http://localhost:8085 -u admin -p admin
```

## Préparer les credentials
Créez un fichier `credentials-external-secrets.yml` à la racine (déjà présent dans ce repo comme exemple). Il doit contenir:
```yaml
github-token: <votre_token_github>
dockerhub-username: <votre_user_dockerhub>
dockerhub-password: <votre_mot_de_passe_ou_token>
dockerhub-repository: bucketsofcodes/external-secrets
```
Remplacez les valeurs par vos identifiants/secrets.

## Déployer le pipeline
```bash
fly -t local set-pipeline \
  -p external-secrets-release-monitor \
  -c pipeline-release-monitor.yml \
  --load-vars-from credentials-external-secrets.yml
```
Répondez "y" si fly demande la confirmation, ou ajoutez `--non-interactive`.

Débloquez (unpause) le pipeline:
```bash
fly -t local unpause-pipeline -p external-secrets-release-monitor
```

## Lancer et observer
Déclencher le job manuellement et suivre les logs:
```bash
fly -t local trigger-job -j external-secrets-release-monitor/check-latest-release --watch
```
Sinon, attendez l'exécution automatique toutes les 15 minutes (ressource `time`).

## À propos du pipeline
- Ressources:
  - `release-timer` (type `time`): tick toutes les 15m
  - `external-secrets-release` (type `github-release`): dernière release publique
  - `external-secrets-source` (type `git`): code source `main`
  - `dockerhub-image` (type `registry-image`): push vers Docker Hub
- Jobs:
  - `check-latest-release`: 
    1) récupère la release, 
    2) enregistre les métadonnées, 
    3) check Docker Hub pour le tag,
    4) si absent: build binaire Go, build image via `concourse/oci-build-task`, push image (tag release + `latest`).

Note: Le push utilise `registry-image` avec `image: image/image.tar` + `additional_tags` pour publier en une seule étape sans messages bruyants côté Docker.

## Nettoyage
Arrêter Concourse:
```bash
./concourse.sh stop
```
Nettoyage (supprime volumes et données, IRREVERSIBLE):
```bash
./concourse.sh cleanup
```

## Références
- Concourse: https://concourse-ci.org
- Ressources `github-release`, `git`, `time`, `registry-image`: https://concourse-ci.org/resources.html
