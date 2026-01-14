# 🏦 Qonto API - Guide de configuration

## 📖 Documentation officielle
[API Qonto Documentation](https://api-doc.qonto.com/)

## 🔑 Étape 1.2 : Validation API Qonto

### 1. Créer un compte développeur

1. Se connecter à [Qonto](https://qonto.com)
2. Aller dans **Paramètres** → **Intégrations & API**
3. Activer l'accès API
4. Générer un **API Secret Key**
5. Récupérer votre **Organization Slug**

⚠️ **Important** : Conserver le token en lieu sûr (ne jamais le committer)

### 2. Configuration dans n8n

#### Méthode 1 : Via Credentials Manager (recommandé)
1. Aller dans n8n → **Credentials** → **New**
2. Rechercher "HTTP Request" ou créer une credential custom
3. Ajouter les headers :
   ```
   Authorization: <YOUR_API_KEY>
   ```

#### Méthode 2 : Variables d'environnement
Dans `.env` :
```bash
QONTO_API_KEY=your_secret_key_here
QONTO_ORGANIZATION_SLUG=your_org_slug
```

### 3. Endpoints à tester (Phase 1.2)

#### 3.1 GET /transactions
**Objectif** : Récupérer l'historique des transactions

**Endpoint** :
```
GET https://thirdparty.qonto.com/v2/transactions
```

**Headers** :
```
Authorization: YOUR_API_KEY
```

**Paramètres query** :
- `status` : settled, pending, declined
- `updated_at_from` : Date ISO 8601
- `updated_at_to` : Date ISO 8601
- `settled_at_from` : Date ISO 8601
- `settled_at_to` : Date ISO 8601
- `per_page` : 100 (max)
- `current_page` : 1

**Exemple avec n8n** :
```json
{
  "nodes": [
    {
      "name": "Get Qonto Transactions",
      "type": "n8n-nodes-base.httpRequest",
      "parameters": {
        "url": "https://thirdparty.qonto.com/v2/transactions",
        "authentication": "predefinedCredentialType",
        "nodeCredentialType": "qontoApi",
        "options": {
          "qs": {
            "per_page": 10,
            "status": "settled"
          }
        }
      }
    }
  ]
}
```

**Réponse attendue** :
```json
{
  "transactions": [
    {
      "transaction_id": "xxx",
      "amount": 1000.00,
      "currency": "EUR",
      "settled_at": "2024-01-15T10:00:00Z",
      "label": "Paiement client XYZ",
      "status": "settled"
    }
  ],
  "meta": {
    "current_page": 1,
    "total_pages": 5,
    "total_count": 50,
    "per_page": 10
  }
}
```

#### 3.2 POST /invoices (CRITIQUE - À valider)
**Objectif** : Créer une facture automatiquement

⚠️ **VALIDATION PHASE 1** : Vérifier si l'API Qonto permet la création de factures via API

**Documentation à consulter** :
- [Qonto API - Invoices](https://api-doc.qonto.com/)
- Vérifier les endpoints disponibles dans la section "Invoices"

**Points à vérifier** :
- [ ] Endpoint POST disponible ?
- [ ] Quels champs sont obligatoires ?
- [ ] Peut-on créer des factures en brouillon ?
- [ ] Format des données client requis
- [ ] Gestion de la TVA
- [ ] Ajout de lignes de facture (items)
- [ ] Génération du PDF automatique ?

**Exemple hypothétique** (à valider) :
```json
POST https://thirdparty.qonto.com/v2/invoices

{
  "invoice": {
    "status": "draft",
    "invoice_number": "FAC-2024-001",
    "issue_date": "2024-01-15",
    "due_date": "2024-02-15",
    "customer": {
      "name": "Client XYZ",
      "email": "client@example.com",
      "address": "123 Rue de Paris, 75001 Paris"
    },
    "items": [
      {
        "description": "Prestation de développement",
        "quantity": 5,
        "unit_price": 500.00,
        "vat_rate": 20.0
      }
    ],
    "currency": "EUR"
  }
}
```

### 4. Limites et quotas API

À documenter après les tests :
- [ ] Nombre de requêtes par minute/heure
- [ ] Taille maximale des réponses
- [ ] Timeout des requêtes
- [ ] Gestion de la pagination

### 5. Workflow de test n8n

**Objectif** : Créer un workflow POC qui :
1. Récupère les 10 dernières transactions
2. Filtre les transactions entrantes (revenus)
3. Tente de créer une facture brouillon

**Checklist** :
- [ ] Node HTTP Request configuré pour Qonto
- [ ] Credentials stockées dans n8n
- [ ] Test GET /transactions réussi
- [ ] Test POST /invoices réussi (si disponible)
- [ ] Gestion des erreurs API
- [ ] Logs des réponses sauvegardés

### 6. Gestion des erreurs

**Codes HTTP à gérer** :
- `200` : Succès
- `401` : Token invalide
- `403` : Accès refusé
- `429` : Rate limit atteint
- `500` : Erreur serveur Qonto

**Stratégie de retry dans n8n** :
- Activer "Retry On Fail"
- Maximum 3 tentatives
- Délai : 5 secondes

### 7. Sécurité

- ✅ Utiliser HTTPS uniquement
- ✅ Ne jamais logger les tokens dans les workflows
- ✅ Rotation régulière des API keys
- ✅ Utiliser le Credentials Manager de n8n
- ✅ Monitorer les accès API dans Qonto

## 📝 Checklist Phase 1.2

- [ ] Token API Qonto généré
- [ ] Credentials configurées dans n8n
- [ ] GET /transactions testé avec succès
- [ ] POST /invoices validé (ou alternative documentée)
- [ ] Limites API documentées
- [ ] Workflow POC fonctionnel
- [ ] Gestion d'erreurs implémentée

## 🔗 Ressources

- [Documentation API Qonto](https://api-doc.qonto.com/)
- [Status Page Qonto](https://status.qonto.com/)
- [Support Qonto](https://support.qonto.com/)
