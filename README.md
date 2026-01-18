# Serveur Dédié Hytale sur Docker (Adapté pour Coolify)

Ce dépôt est une version modifiée du projet original de [Otorexer](https://github.com/Otorexer/hytale-docker-server), améliorée pour un déploiement fluide sur Coolify et une meilleure gestion des permissions.

Il inclut :

- **Compatibilité Coolify :** Configuration optimisée pour les déploiements automatisés.
- **Mises à jour automatiques :** Télécharge les derniers fichiers du jeu au démarrage.
- **Redémarrage automatique :** Un système de surveillance (watchdog) détecte les plantages et redémarre le serveur.
- **Persistance :** Une logique intelligente préserve vos fichiers d'authentification et de configuration.

**Image Docker :** `ghcr.io/adrien-dids/hytale-server:latest`

## Prérequis

- Docker Engine
- Docker Compose
- (Optionnel) Une instance Coolify

## Démarrage Rapide

1. Créez un fichier `docker-compose.yml` :

```yaml
services:
  hytale:
    image: ghcr.io/adrien-dids/hytale-server:latest
    container_name: hytale-server
    user: root
    restart: unless-stopped
    ports:
      - "5520:5520/udp"
    volumes:
      - hytale_data:/hytale/data
    environment:
      - RAM_MAX=8G
      - RAM_MIN=4G
    stdin_open: true
    tty: true
volumes:
  hytale_data:
    name: hytale_data
```

2. Démarrez le serveur :

```bash
docker compose up -d
```

## Important : Première Configuration

Vous devez authentifier le serveur **et sauvegarder les identifiants** manuellement la première fois.

1. **Attachez-vous à la console :**

```bash
docker attach hytale-server
```

_(Si vous ne voyez rien, appuyez sur Entrée)_.

2. **Connexion :**
Exécutez la commande :

```text
/auth login device
```

Suivez le lien fourni pour vous authentifier.

3. **Activer la Persistance :**
Par défaut, Hytale supprime votre connexion lors du redémarrage. Pour corriger cela, exécutez :

```text
/auth persistence Encrypted
```

**Vous devez voir le message "Credentials saved to..." avant de continuer.**

4. **Détacher :**
Appuyez sur `Ctrl + P` puis `Ctrl + Q` pour laisser la console tourner en arrière-plan.

## Fonctionnalités

### Mises à jour Intelligentes

Le serveur vérifie les mises à jour à chaque redémarrage. Il crée une sauvegarde temporaire de vos fichiers critiques (`configs.json`, `permissions.json`, `auth.enc`), met à jour le jeu, puis restaure vos fichiers.

### Watchdog Anti-Crash

Si le serveur gèle ou lance une `NullPointerException` (courant en Bêta), le watchdog intégré détecte l'erreur dans les logs et redémarre le conteneur automatiquement.

## Accès Console

Pour exécuter des commandes comme `/op` ou `/gamemode` :

```bash
docker attach hytale-server
```

## Crédits et Avertissement

Ce projet est basé sur le travail de [Otorexer/hytale-docker-server](https://github.com/Otorexer/hytale-docker-server).
Modifié et maintenu par [Adrien-Dids](https://github.com/Adrien-Dids/hytale-docker).

Ceci est une image Docker maintenue par la communauté. Elle n'est pas officiellement affiliée, approuvée ou liée à Hypixel Studios. Tous les fichiers de jeu sont téléchargés directement depuis les sources officielles pendant l'exécution du conteneur.
