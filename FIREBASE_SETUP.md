# Guide d'installation Firebase pour Omra Track

## Étapes de configuration Firebase

### 1. Création du projet Firebase

1. Aller sur [Firebase Console](https://console.firebase.google.com)
2. Cliquer sur "Ajouter un projet"
3. Nommer le projet "omra-track-prod" (ou selon votre préférence)
4. Activer Google Analytics (recommandé)
5. Sélectionner un compte Analytics existant ou en créer un nouveau

### 2. Configuration de l'authentification

1. Dans la console Firebase, aller dans "Authentication"
2. Cliquer sur "Commencer"
3. Aller dans l'onglet "Sign-in method"
4. Activer "E-mail/Mot de passe"
5. Optionnel : Activer "Lien e-mail (connexion sans mot de passe)"

### 3. Configuration de Firestore

1. Aller dans "Firestore Database"
2. Cliquer sur "Créer une base de données"
3. Choisir "Commencer en mode test" (nous configurerons les règles plus tard)
4. Sélectionner une région proche de vos utilisateurs (ex: europe-west1)

### 4. Configuration des applications

#### Application Android

1. Dans la console Firebase, cliquer sur l'icône Android
2. Renseigner le nom du package : `com.omratrack.app`
3. Renseigner le nom de l'application : `Omra Track`
4. Télécharger le fichier `google-services.json`
5. Placer le fichier dans `android/app/`

#### Application iOS

1. Cliquer sur l'icône iOS
2. Renseigner l'ID du bundle : `com.omratrack.app`
3. Renseigner le nom de l'application : `Omra Track`
4. Télécharger le fichier `GoogleService-Info.plist`
5. Placer le fichier dans `ios/Runner/`

#### Application Web (Interface Admin)

1. Cliquer sur l'icône Web
2. Renseigner le nom de l'application : `Omra Track Admin`
3. Cocher "Configurer Firebase Hosting"
4. Copier la configuration JavaScript fournie

### 5. Configuration des règles Firestore

Remplacer les règles par défaut par :

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Fonction helper pour vérifier l'appartenance à un groupe
    function isGroupMember(groupId) {
      return request.auth != null && 
        request.auth.uid in get(/databases/$(database)/documents/groups/$(groupId)).data.memberIds;
    }
    
    // Fonction helper pour vérifier si l'utilisateur est admin d'un groupe
    function isGroupAdmin(groupId) {
      return request.auth != null && 
        request.auth.uid == get(/databases/$(database)/documents/groups/$(groupId)).data.adminId;
    }
    
    // Règles pour les utilisateurs
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      allow read: if request.auth != null && 
        resource.data.groupId != "" && 
        isGroupMember(resource.data.groupId);
      allow read: if request.auth != null && 
        resource.data.groupId != "" && 
        isGroupAdmin(resource.data.groupId);
    }
    
    // Règles pour les groupes
    match /groups/{groupId} {
      allow read, write: if isGroupAdmin(groupId);
      allow read: if isGroupMember(groupId);
      allow create: if request.auth != null && 
        request.auth.uid == request.resource.data.adminId;
    }
    
    // Règles pour les contacts
    match /contacts/{contactId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.isAdmin == true;
    }
  }
}
```

### 6. Configuration des index Firestore

Créer les index composites suivants dans l'onglet "Index" :

1. **Collection : users**
   - Champs : groupId (Ascending), lastLocationUpdate (Descending)
   - Statut de requête : Activé

2. **Collection : groups**
   - Champs : adminId (Ascending), isActive (Ascending)
   - Statut de requête : Activé

### 7. Configuration Firebase Hosting (pour l'interface admin)

1. Installer Firebase CLI :
```bash
npm install -g firebase-tools
```

2. Se connecter à Firebase :
```bash
firebase login
```

3. Initialiser le projet :
```bash
cd omra-track-admin
firebase init hosting
```

4. Sélectionner le projet créé précédemment
5. Définir le dossier public : `dist`
6. Configurer comme SPA : Oui
7. Ne pas écraser index.html : Non

### 8. Variables d'environnement

#### Pour l'application Flutter

Créer le fichier `lib/config/firebase_config.dart` :

```dart
class FirebaseConfig {
  static const String projectId = 'votre-project-id';
  static const String apiKey = 'votre-api-key';
  static const String authDomain = 'votre-project-id.firebaseapp.com';
  static const String storageBucket = 'votre-project-id.appspot.com';
  static const String messagingSenderId = 'votre-sender-id';
  static const String appId = 'votre-app-id';
}
```

#### Pour l'interface web

Créer le fichier `omra-track-admin/.env` :

```env
VITE_FIREBASE_API_KEY=votre-api-key
VITE_FIREBASE_AUTH_DOMAIN=votre-project-id.firebaseapp.com
VITE_FIREBASE_PROJECT_ID=votre-project-id
VITE_FIREBASE_STORAGE_BUCKET=votre-project-id.appspot.com
VITE_FIREBASE_MESSAGING_SENDER_ID=votre-sender-id
VITE_FIREBASE_APP_ID=votre-app-id
```

### 9. Configuration Google Maps

1. Aller sur [Google Cloud Console](https://console.cloud.google.com)
2. Sélectionner le projet Firebase (ou en créer un nouveau)
3. Activer les APIs suivantes :
   - Maps SDK for Android
   - Maps SDK for iOS
   - Maps JavaScript API
   - Geocoding API

4. Créer une clé API :
   - Aller dans "Identifiants"
   - Cliquer sur "Créer des identifiants" > "Clé API"
   - Restreindre la clé aux APIs activées
   - Ajouter les restrictions d'application (package Android, bundle iOS, domaines web)

### 10. Données initiales

Créer les contacts par défaut dans Firestore :

```javascript
// Collection: contacts
{
  "id": "guide",
  "name": "Guide du groupe",
  "phoneNumber": "+33 6 XX XX XX XX",
  "description": "Votre guide pendant le voyage",
  "type": "guide"
}

{
  "id": "agence",
  "name": "Agence de voyage",
  "phoneNumber": "+33 1 XX XX XX XX",
  "description": "Service client de l'agence",
  "type": "agency"
}

{
  "id": "ambassade",
  "name": "Ambassade de France",
  "phoneNumber": "+966 11 XXX XXXX",
  "description": "Ambassade de France en Arabie Saoudite",
  "type": "embassy"
}

{
  "id": "urgences",
  "name": "Urgences locales",
  "phoneNumber": "997",
  "description": "Numéro d'urgence en Arabie Saoudite",
  "type": "emergency"
}
```

### 11. Test de la configuration

1. Lancer l'application Flutter en mode debug
2. Créer un compte de test
3. Vérifier que les données apparaissent dans Firestore
4. Tester la géolocalisation
5. Vérifier l'interface web d'administration

### 12. Déploiement en production

1. Modifier les règles Firestore pour la production
2. Configurer les domaines autorisés dans Authentication
3. Déployer l'interface web :
```bash
cd omra-track-admin
npm run build
firebase deploy --only hosting
```

4. Générer les builds de production pour mobile
5. Configurer les certificats de signature

### Dépannage courant

**Erreur : "Default FirebaseApp is not initialized"**
- Vérifier que les fichiers de configuration sont bien placés
- S'assurer que Firebase.initializeApp() est appelé avant toute utilisation

**Erreur : "Permission denied" dans Firestore**
- Vérifier les règles de sécurité
- S'assurer que l'utilisateur est bien authentifié

**Erreur : "API key not valid"**
- Vérifier que la clé API Google Maps est correcte
- S'assurer que les APIs nécessaires sont activées

**L'interface web ne se charge pas**
- Vérifier la configuration des variables d'environnement
- S'assurer que le domaine est autorisé dans Firebase Authentication

### Support

Pour toute question sur la configuration Firebase :
- Documentation officielle : https://firebase.google.com/docs
- Support Firebase : https://firebase.google.com/support
- Communauté : https://stackoverflow.com/questions/tagged/firebase

---

*Guide créé pour Omra Track v1.0 - Juillet 2025*

