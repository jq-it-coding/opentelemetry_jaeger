# 💼 Freelance Cockpit (n8n)

## 🎯 Objectif
Application de gestion de trésorerie prévisionnelle avec génération automatique de factures, synchronisée avec Qonto et Google Agenda.

## 🏗️ Architecture
- **n8n** : Orchestration des workflows
- **PostgreSQL** : Base de données pour n8n et données métier
- **Docker Compose** : Déploiement containerisé

## 📋 Plan de développement

### Phase 1 : Setup & Validation technique (Semaine 1)

#### Étape 1.1 : Environnement n8n
- [ ] Instance n8n opérationnelle (Docker/Compose)
- [ ] Base de données PostgreSQL dédiée au projet
- [ ] Credentials manager configuré pour stocker les tokens API

#### Étape 1.2 : Validation API Qonto
- [ ] Créer compte développeur Qonto et générer token API
- [ ] Tester endpoint `GET /transactions` (récupération historique)
- [ ] **CRITIQUE** : Tester endpoint `POST` création facture (vérifier faisabilité)
- [ ] Documenter les limites/quotas API Qonto
- [ ] Workflow n8n de test : lire dernières transactions + créer facture brouillon

#### Étape 1.3 : Validation API Google Calendar
- [ ] Setup OAuth2 Google Workspace (credentials + refresh token)
- [ ] Tester création événement dans l'agenda via n8n
- [ ] Définir convention de nommage événements (ex: `[Mission BL] Journée travaillée`)

#### ✅ Livrable Phase 1
- 2 workflows n8n de POC fonctionnels (Qonto + Google)
- Documentation des APIs

## 🚀 Démarrage rapide

### Prérequis
- Docker & Docker Compose
- Git

### Installation

1. **Cloner le projet**
```bash
git clone <repo-url>
cd opentelemetry_jaeger
```

2. **Configurer les variables d'environnement**
```bash
cp .env.example .env
# Éditer .env avec vos valeurs
```

3. **Démarrer les services**
```bash
docker-compose up -d
```

4. **Accéder à n8n**
- Interface : http://localhost:5678
- Identifiants : À configurer au premier lancement

## 📁 Structure du projet

```
.
├── docker-compose.yml       # Configuration des services
├── .env.example            # Template des variables d'environnement
├── docs/                   # Documentation
│   ├── qonto-api.md       # Guide API Qonto
│   └── google-calendar.md # Guide Google Calendar OAuth
├── workflows/             # Workflows n8n (exports JSON)
└── README.md
```

## 🔑 Configuration des APIs

### Qonto API
Voir [docs/qonto-api.md](docs/qonto-api.md)

### Google Calendar API
Voir [docs/google-calendar.md](docs/google-calendar.md)

## 📊 Workflows disponibles

À compléter durant la Phase 1...

## 🛠️ Développement

### Sauvegarder un workflow
Les workflows n8n peuvent être exportés en JSON et versionnés dans `workflows/`

### Backup PostgreSQL
```bash
docker-compose exec postgres pg_dump -U n8n n8n > backup_$(date +%Y%m%d).sql
```

## 📝 Notes techniques

- **n8n version** : latest (stable)
- **PostgreSQL version** : 15
- **Port n8n** : 5678
- **Port PostgreSQL** : 5432 (non exposé par défaut)

## 🔐 Sécurité

- Ne jamais committer le fichier `.env`
- Utiliser le Credentials Manager de n8n pour les tokens API
- Rotation régulière des tokens API

## 📚 Ressources

- [n8n Documentation](https://docs.n8n.io/)
- [Qonto API Documentation](https://api-doc.qonto.com/)
- [Google Calendar API](https://developers.google.com/calendar/api/guides/overview)

## 🐛 Troubleshooting

### n8n ne démarre pas
```bash
docker-compose logs n8n
docker-compose restart n8n
```

### Base de données corrompue
```bash
docker-compose down
docker volume rm opentelemetry_jaeger_postgres_data
docker-compose up -d
```

## 📄 License

Projet privé - Tous droits réservés
