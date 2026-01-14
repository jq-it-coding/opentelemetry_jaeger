# 🔄 Workflows n8n - Freelance Cockpit

Ce dossier contient les workflows n8n exportés au format JSON.

## 📁 Structure

```
workflows/
├── README.md                           # Ce fichier
├── 01-poc-qonto-transactions.json     # POC récupération transactions Qonto
├── 02-poc-google-calendar.json        # POC création événements Google Calendar
└── 03-poc-integration.json            # POC intégration complète
```

## 🔄 Importer un workflow dans n8n

1. Ouvrir n8n : http://localhost:5678
2. Cliquer sur **Import from File**
3. Sélectionner le fichier `.json`
4. Configurer les credentials nécessaires
5. Activer le workflow

## 💾 Exporter un workflow depuis n8n

1. Ouvrir le workflow dans n8n
2. Cliquer sur les **trois points** (menu)
3. Sélectionner **Download**
4. Sauvegarder dans ce dossier
5. Commit dans Git

## 📝 Convention de nommage

```
<numéro>-<type>-<nom-descriptif>.json
```

**Exemples** :
- `01-poc-qonto-transactions.json`
- `10-prod-invoice-generator.json`
- `20-schedule-monthly-forecast.json`

**Types** :
- `poc` : Proof of Concept (Phase 1)
- `dev` : Développement (Phase 2+)
- `prod` : Production
- `schedule` : Workflows programmés
- `webhook` : Workflows déclenchés par webhook

## 🎯 Workflows Phase 1

### 1. POC Qonto Transactions
**Fichier** : `01-poc-qonto-transactions.json`

**Objectif** : Tester la récupération des transactions Qonto

**Nodes** :
- HTTP Request → Qonto API GET /transactions
- Function → Parser les données
- Set → Formater pour stockage

**Déclencheur** : Manuel

### 2. POC Google Calendar
**Fichier** : `02-poc-google-calendar.json`

**Objectif** : Tester la création d'événements dans Google Agenda

**Nodes** :
- Google Calendar → Create Event
- Function → Parser la réponse

**Déclencheur** : Manuel

### 3. POC Intégration
**Fichier** : `03-poc-integration.json`

**Objectif** : Workflow complet de test

**Flow** :
1. Récupérer événements Google Calendar du mois
2. Filtrer événements facturables `[Mission XXX]`
3. Calculer heures travaillées par client
4. Créer brouillon de facture dans Qonto (si disponible)

**Déclencheur** : Manuel

## ⚙️ Configuration des Workflows

Chaque workflow nécessite des **credentials** configurées dans n8n :
- **Qonto API** : HTTP Request avec Authorization header
- **Google Calendar** : OAuth2

Voir :
- [docs/qonto-api.md](../docs/qonto-api.md)
- [docs/google-calendar.md](../docs/google-calendar.md)

## 🐛 Troubleshooting

### Erreur "Credentials not found"
→ Configurer les credentials dans n8n avant d'importer

### Erreur "Node type not found"
→ Mettre à jour n8n : `docker-compose pull n8n`

### Workflow ne se déclenche pas
→ Vérifier que le workflow est **activé** (toggle en haut à droite)

## 📚 Ressources

- [n8n Workflows Documentation](https://docs.n8n.io/workflows/)
- [n8n Nodes Library](https://docs.n8n.io/integrations/builtin/core-nodes/)
