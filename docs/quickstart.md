# 🚀 Guide de démarrage rapide - Freelance Cockpit

## ⚡ Installation en 5 minutes

### 1. Prérequis
- [Docker](https://www.docker.com/get-started) installé
- [Docker Compose](https://docs.docker.com/compose/install/) installé
- Git installé

### 2. Cloner et configurer

```bash
# Cloner le projet
git clone <repo-url>
cd opentelemetry_jaeger

# Copier le fichier d'environnement
cp .env.example .env

# IMPORTANT : Éditer .env et générer une clé de chiffrement
# Linux/macOS :
openssl rand -base64 32

# Windows (PowerShell) :
[Convert]::ToBase64String((1..32 | ForEach-Object { Get-Random -Minimum 0 -Maximum 256 }))

# Copier la clé générée dans .env → N8N_ENCRYPTION_KEY
```

### 3. Personnaliser .env

Éditer `.env` et modifier au minimum :
```bash
# Sécurité (OBLIGATOIRE)
POSTGRES_PASSWORD=votre_mot_de_passe_securise
N8N_BASIC_AUTH_PASSWORD=votre_mot_de_passe_securise
N8N_ENCRYPTION_KEY=la_cle_generee_precedemment

# Optionnel
TIMEZONE=Europe/Paris  # Votre timezone
```

### 4. Démarrer les services

```bash
# Démarrer n8n + PostgreSQL
docker-compose up -d

# Vérifier que tout est démarré
docker-compose ps

# Suivre les logs (optionnel)
docker-compose logs -f
```

**Attendu** :
```
NAME                      STATUS    PORTS
freelance-cockpit-db      Up        5432/tcp
freelance-cockpit-n8n     Up        0.0.0.0:5678->5678/tcp
```

### 5. Accéder à n8n

Ouvrir dans votre navigateur :
```
http://localhost:5678
```

**Identifiants par défaut** :
- **Utilisateur** : `admin` (ou valeur dans .env)
- **Mot de passe** : Celui défini dans `.env`

### 6. Premier workflow de test

1. Dans n8n, cliquer sur **New Workflow**
2. Ajouter un node **Schedule Trigger**
3. Ajouter un node **Set** avec des données de test
4. Cliquer sur **Execute Workflow**
5. ✅ Si tout fonctionne, vous êtes prêt !

## 🎯 Phase 1 : Étapes suivantes

### Étape 1.2 : Configurer Qonto API
📖 Suivre le guide : [docs/qonto-api.md](./qonto-api.md)

**Résumé rapide** :
1. Créer token API Qonto
2. Dans n8n → Credentials → New → HTTP Request
3. Ajouter header `Authorization: <token>`
4. Tester GET /transactions

### Étape 1.3 : Configurer Google Calendar
📖 Suivre le guide : [docs/google-calendar.md](./google-calendar.md)

**Résumé rapide** :
1. Créer projet Google Cloud
2. Activer Calendar API
3. Générer OAuth2 credentials
4. Obtenir Refresh Token
5. Configurer dans n8n
6. Tester création événement

## 🛠️ Commandes utiles

### Gestion des services
```bash
# Démarrer
docker-compose up -d

# Arrêter
docker-compose down

# Redémarrer
docker-compose restart

# Voir les logs
docker-compose logs -f n8n

# Voir l'état
docker-compose ps
```

### Backup PostgreSQL
```bash
# Créer un backup
docker-compose exec postgres pg_dump -U n8n n8n > backup_$(date +%Y%m%d).sql

# Restaurer un backup
docker-compose exec -T postgres psql -U n8n n8n < backup_20240115.sql
```

### Accéder à PostgreSQL
```bash
# Via psql dans le container
docker-compose exec postgres psql -U n8n

# Commandes psql utiles
\l              # Lister les bases de données
\c n8n          # Se connecter à la base n8n
\dt             # Lister les tables
\q              # Quitter
```

## 🐛 Résolution de problèmes

### Problème : Port 5678 déjà utilisé
**Solution** : Modifier `N8N_PORT` dans `.env`
```bash
N8N_PORT=5679
```
Puis redémarrer :
```bash
docker-compose down && docker-compose up -d
```

### Problème : n8n ne démarre pas
**Diagnostic** :
```bash
docker-compose logs n8n
```

**Solutions courantes** :
1. Vérifier que PostgreSQL est bien démarré :
   ```bash
   docker-compose ps postgres
   ```

2. Vérifier les variables d'environnement :
   ```bash
   docker-compose config
   ```

3. Supprimer et recréer :
   ```bash
   docker-compose down -v
   docker-compose up -d
   ```

### Problème : Impossible de se connecter à n8n
**Vérifications** :
1. Service actif : `docker-compose ps`
2. Port accessible : `curl http://localhost:5678/healthz`
3. Firewall/antivirus : Autoriser le port 5678

### Problème : Base de données corrompue
**Solution nucléaire** (⚠️ perte de données) :
```bash
docker-compose down
docker volume rm freelance-cockpit-postgres-data
docker volume rm freelance-cockpit-n8n-data
docker-compose up -d
```

## 📊 Monitoring

### Healthcheck n8n
```bash
curl http://localhost:5678/healthz
# Réponse attendue : {"status":"ok"}
```

### Vérifier la connexion PostgreSQL
```bash
docker-compose exec postgres pg_isready -U n8n
# Réponse attendue : /var/run/postgresql:5432 - accepting connections
```

### Logs en temps réel
```bash
# Tous les services
docker-compose logs -f

# Seulement n8n
docker-compose logs -f n8n

# Seulement PostgreSQL
docker-compose logs -f postgres
```

## 🔒 Sécurité - Checklist avant déploiement

- [ ] `N8N_ENCRYPTION_KEY` générée aléatoirement
- [ ] `POSTGRES_PASSWORD` complexe (16+ caractères)
- [ ] `N8N_BASIC_AUTH_PASSWORD` complexe
- [ ] `.env` ajouté au `.gitignore`
- [ ] Tokens API stockés dans Credentials Manager n8n
- [ ] Backups automatiques configurés
- [ ] HTTPS activé (si production)

## 🎓 Ressources d'apprentissage

### Documentation n8n
- [Getting Started](https://docs.n8n.io/getting-started/)
- [Nodes Library](https://docs.n8n.io/integrations/builtin/)
- [Workflows Examples](https://n8n.io/workflows/)

### Tutoriels vidéo
- [n8n YouTube Channel](https://www.youtube.com/@n8n-io)
- [n8n Community Forum](https://community.n8n.io/)

### Templates utiles
- [Invoice Automation](https://n8n.io/workflows/?categories=finance)
- [Calendar Integration](https://n8n.io/workflows/?categories=productivity)

## ✅ Checklist de validation Phase 1

### Environnement (1.1)
- [ ] n8n accessible sur http://localhost:5678
- [ ] Connexion à PostgreSQL fonctionnelle
- [ ] Workflow de test exécuté avec succès
- [ ] Credentials Manager accessible

### API Qonto (1.2)
- [ ] Token API Qonto obtenu
- [ ] GET /transactions testé avec succès
- [ ] POST /invoices validé (ou alternative)
- [ ] Workflow POC Qonto fonctionnel

### API Google Calendar (1.3)
- [ ] OAuth2 configuré
- [ ] Création événement testée
- [ ] Convention de nommage définie
- [ ] Workflow POC Calendar fonctionnel

## 📞 Support

- **Documentation** : [docs/](./docs/)
- **Issues** : Créer une issue sur GitHub
- **n8n Community** : [community.n8n.io](https://community.n8n.io/)

---

**Temps estimé Phase 1** : 2-4 heures selon votre familiarité avec les APIs
