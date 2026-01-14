# 📅 Google Calendar API - Guide de configuration

## 📖 Documentation officielle
[Google Calendar API Documentation](https://developers.google.com/calendar/api/guides/overview)

## 🔑 Étape 1.3 : Validation API Google Calendar

### 1. Setup OAuth2 Google Workspace

#### 1.1 Créer un projet Google Cloud
1. Aller sur [Google Cloud Console](https://console.cloud.google.com/)
2. Créer un nouveau projet : **"Freelance Cockpit"**
3. Activer l'API Google Calendar :
   - **APIs & Services** → **Library**
   - Rechercher "Google Calendar API"
   - Cliquer sur **Enable**

#### 1.2 Créer les credentials OAuth2
1. **APIs & Services** → **Credentials**
2. Cliquer sur **Create Credentials** → **OAuth 2.0 Client ID**
3. Configurer l'écran de consentement OAuth :
   - Type : **Application de bureau** ou **Application Web**
   - Nom : **Freelance Cockpit n8n**
   - Scopes requis :
     - `https://www.googleapis.com/auth/calendar`
     - `https://www.googleapis.com/auth/calendar.events`
4. Télécharger le fichier `credentials.json`

⚠️ **Important** : Ne jamais committer ce fichier (déjà dans .gitignore)

#### 1.3 Obtenir le Refresh Token
**Méthode 1 : Via OAuth2 Playground (recommandé)**
1. Aller sur [OAuth2 Playground](https://developers.google.com/oauthplayground/)
2. Cliquer sur ⚙️ en haut à droite → **Use your own OAuth credentials**
3. Entrer votre `Client ID` et `Client Secret`
4. Dans la colonne de gauche, sélectionner :
   - `Google Calendar API v3`
   - Cocher `https://www.googleapis.com/auth/calendar`
5. Cliquer sur **Authorize APIs**
6. Se connecter avec votre compte Google
7. Accepter les permissions
8. Cliquer sur **Exchange authorization code for tokens**
9. Copier le **Refresh Token** obtenu

**Méthode 2 : Script Node.js local**
```javascript
// get-google-token.js
const {google} = require('googleapis');
const readline = require('readline');

const credentials = require('./credentials.json');
const {client_id, client_secret, redirect_uris} = credentials.installed;
const oAuth2Client = new google.auth.OAuth2(client_id, client_secret, redirect_uris[0]);

const SCOPES = ['https://www.googleapis.com/auth/calendar'];
const authUrl = oAuth2Client.generateAuthUrl({
  access_type: 'offline',
  scope: SCOPES,
});

console.log('Autoriser cette app en visitant:', authUrl);
const rl = readline.createInterface({
  input: process.stdin,
  output: process.stdout,
});

rl.question('Entrer le code de la page: ', (code) => {
  rl.close();
  oAuth2Client.getToken(code, (err, token) => {
    if (err) return console.error('Erreur:', err);
    console.log('Refresh Token:', token.refresh_token);
  });
});
```

#### 1.4 Configuration dans n8n

**Via Credentials Manager (recommandé)** :
1. n8n → **Credentials** → **New**
2. Rechercher **"Google Calendar OAuth2 API"**
3. Remplir :
   - **Client ID** : Votre Client ID
   - **Client Secret** : Votre Client Secret
   - **Auth URI** : `https://accounts.google.com/o/oauth2/auth`
   - **Token URI** : `https://oauth2.googleapis.com/token`
   - **Scopes** : `https://www.googleapis.com/auth/calendar`
4. Cliquer sur **Connect my account** et autoriser

**Via variables d'environnement** :
Dans `.env` :
```bash
GOOGLE_CLIENT_ID=your_client_id.apps.googleusercontent.com
GOOGLE_CLIENT_SECRET=your_client_secret
GOOGLE_REFRESH_TOKEN=your_refresh_token
```

### 2. Test : Créer un événement via n8n

#### 2.1 Workflow de test basique

**Node Google Calendar** :
```json
{
  "nodes": [
    {
      "name": "Create Event",
      "type": "n8n-nodes-base.googleCalendar",
      "parameters": {
        "operation": "create",
        "calendarId": "primary",
        "start": "2024-01-15T09:00:00",
        "end": "2024-01-15T17:00:00",
        "summary": "[Mission BL] Journée travaillée",
        "description": "Développement feature XYZ"
      }
    }
  ]
}
```

#### 2.2 Test avec HTTP Request (alternative)

**Endpoint** :
```
POST https://www.googleapis.com/calendar/v3/calendars/primary/events
```

**Headers** :
```
Authorization: Bearer <ACCESS_TOKEN>
Content-Type: application/json
```

**Body** :
```json
{
  "summary": "[Mission BL] Journée travaillée",
  "description": "Développement feature XYZ - 8h",
  "start": {
    "dateTime": "2024-01-15T09:00:00+01:00",
    "timeZone": "Europe/Paris"
  },
  "end": {
    "dateTime": "2024-01-15T17:00:00+01:00",
    "timeZone": "Europe/Paris"
  },
  "colorId": "9",
  "reminders": {
    "useDefault": false
  }
}
```

**Réponse attendue** :
```json
{
  "id": "event_unique_id",
  "status": "confirmed",
  "summary": "[Mission BL] Journée travaillée",
  "start": {
    "dateTime": "2024-01-15T09:00:00+01:00"
  },
  "end": {
    "dateTime": "2024-01-15T17:00:00+01:00"
  },
  "htmlLink": "https://www.google.com/calendar/event?eid=xxx"
}
```

### 3. Convention de nommage des événements

**Format standardisé** :
```
[Mission <CODE_CLIENT>] <Description courte>
```

**Exemples** :
- `[Mission BL] Développement API`
- `[Mission ACME] Réunion client`
- `[Mission XYZ] Code review`
- `[Interne] Prospection commerciale`

**Avantages** :
- Parsing facile dans les workflows n8n
- Identification rapide du client
- Agrégation automatique par mission

**Regex de détection** :
```regex
^\[Mission ([A-Z]+)\]\s+(.+)$
```

**Code JavaScript dans n8n** :
```javascript
const eventName = $json.summary;
const regex = /^\[Mission ([A-Z]+)\]\s+(.+)$/;
const match = eventName.match(regex);

if (match) {
  return {
    clientCode: match[1],
    description: match[2],
    isBillable: true
  };
}
return { isBillable: false };
```

### 4. Récupération des événements (pour calcul trésorerie)

**Endpoint** :
```
GET https://www.googleapis.com/calendar/v3/calendars/primary/events
```

**Paramètres query importants** :
- `timeMin` : Date début (ISO 8601)
- `timeMax` : Date fin (ISO 8601)
- `q` : Recherche texte (ex: "Mission")
- `singleEvents` : true (pour événements récurrents)
- `orderBy` : startTime

**Exemple n8n** :
```json
{
  "nodes": [
    {
      "name": "Get Mission Events",
      "type": "n8n-nodes-base.googleCalendar",
      "parameters": {
        "operation": "getAll",
        "calendarId": "primary",
        "options": {
          "timeMin": "2024-01-01T00:00:00Z",
          "timeMax": "2024-01-31T23:59:59Z",
          "query": "[Mission"
        }
      }
    }
  ]
}
```

### 5. Calcul du temps de travail facturable

**Workflow logique** :
1. Récupérer événements du mois en cours
2. Filtrer ceux qui commencent par `[Mission`
3. Calculer durée en heures
4. Grouper par code client
5. Multiplier par taux horaire

**Node Function dans n8n** :
```javascript
const events = $input.all();
const billableEvents = events.filter(e =>
  e.json.summary.startsWith('[Mission')
);

const grouped = billableEvents.reduce((acc, event) => {
  const match = event.json.summary.match(/^\[Mission ([A-Z]+)\]/);
  const clientCode = match ? match[1] : 'UNKNOWN';

  const start = new Date(event.json.start.dateTime);
  const end = new Date(event.json.end.dateTime);
  const hours = (end - start) / (1000 * 60 * 60);

  if (!acc[clientCode]) {
    acc[clientCode] = { hours: 0, events: [] };
  }

  acc[clientCode].hours += hours;
  acc[clientCode].events.push(event.json.summary);

  return acc;
}, {});

return Object.entries(grouped).map(([code, data]) => ({
  json: {
    clientCode: code,
    totalHours: data.hours,
    eventCount: data.events.length,
    events: data.events
  }
}));
```

### 6. Gestion des couleurs d'événements

**Code couleurs Google Calendar** :
```javascript
const COLOR_CODES = {
  '1': 'Lavande',    // Prospection
  '2': 'Sauge',      // Meetings
  '9': 'Bleu',       // Mission facturable ⭐
  '11': 'Rouge',     // Urgent
  '5': 'Jaune'       // À facturer
};
```

**Dans n8n** :
```json
{
  "colorId": "9"  // Bleu pour missions facturables
}
```

### 7. Limites et quotas API

**Quotas Google Calendar API (gratuit)** :
- 1 000 000 requêtes/jour
- 10 requêtes/seconde/utilisateur

**Bonnes pratiques** :
- Utiliser `timeMin` et `timeMax` pour limiter les résultats
- Activer `singleEvents: true` pour événements récurrents
- Mettre en cache les résultats dans PostgreSQL

### 8. Sécurité

- ✅ Utiliser OAuth2 avec refresh token
- ✅ Ne jamais exposer le Client Secret
- ✅ Restreindre les scopes au minimum nécessaire
- ✅ Révoquer les tokens inutilisés
- ✅ Monitorer les accès via Google Cloud Console

## 📝 Checklist Phase 1.3

- [ ] Projet Google Cloud créé
- [ ] API Google Calendar activée
- [ ] Client ID & Secret obtenus
- [ ] Refresh Token généré
- [ ] Credentials configurées dans n8n
- [ ] Test création événement réussi
- [ ] Convention de nommage définie
- [ ] Workflow POC fonctionnel

## 🔗 Ressources

- [Google Calendar API v3](https://developers.google.com/calendar/api/v3/reference)
- [OAuth2 Playground](https://developers.google.com/oauthplayground/)
- [Google Cloud Console](https://console.cloud.google.com/)
- [n8n Google Calendar Node](https://docs.n8n.io/integrations/builtin/app-nodes/n8n-nodes-base.googlecalendar/)
