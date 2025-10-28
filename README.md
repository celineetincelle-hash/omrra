# Omra Track - Application de Géolocalisation de Groupe

## Table des matières

1. [Introduction](#introduction)
2. [Fonctionnalités](#fonctionnalités)
3. [Architecture technique](#architecture-technique)
4. [Installation et configuration](#installation-et-configuration)
5. [Guide d'utilisation](#guide-dutilisation)
6. [Interface d'administration](#interface-dadministration)
7. [Configuration Firebase](#configuration-firebase)
8. [Déploiement](#déploiement)
9. [Maintenance et support](#maintenance-et-support)
10. [FAQ](#faq)

## Introduction

Omra Track est une application mobile développée avec Flutter qui permet aux voyageurs effectuant le pèlerinage de l'Omra de rester connectés avec leur groupe et leur guide en temps réel. L'application offre une solution complète de géolocalisation, de communication et de gestion de groupe pour assurer la sécurité et la coordination des pèlerins.

### Objectifs principaux

L'application répond aux besoins spécifiques des agences de voyage organisant des pèlerinages en offrant :

- **Sécurité** : Localisation en temps réel de tous les membres du groupe
- **Communication** : Accès rapide aux numéros d'urgence et contacts importants
- **Simplicité** : Interface intuitive adaptée à tous les âges
- **Fiabilité** : Fonctionnement stable même dans des conditions de réseau difficiles

## Fonctionnalités

### Pour les voyageurs

#### Page d'accueil
- Présentation de l'agence avec logo personnalisé
- Liste des circuits disponibles
- Accès rapide aux fonctionnalités principales
- Interface moderne et intuitive

#### Géolocalisation
- Affichage de la position personnelle sur carte interactive
- Visualisation de la position du guide/admin
- Mise à jour automatique toutes les 10 secondes
- Calcul et affichage de la distance avec le guide
- Gestion intelligente des permissions de localisation

#### Rejoindre un groupe
- Scanner de QR code intégré pour rejoindre rapidement un groupe
- Saisie manuelle du code de groupe en alternative
- Validation automatique et confirmation d'adhésion

#### Numéros utiles
- Liste personnalisable de contacts d'urgence
- Appel direct depuis l'application
- Envoi de SMS rapide
- Contacts prédéfinis : guide, agence, ambassade, urgences locales

### Pour les administrateurs

#### Gestion des groupes
- Création de nouveaux groupes avec codes QR uniques
- Gestion des membres (ajout/suppression)
- Visualisation des informations détaillées de chaque groupe
- Suivi de l'activité des groupes

#### Surveillance en temps réel
- Carte interactive montrant tous les membres
- Historique des positions
- Alertes en cas de membre éloigné
- Statistiques de connexion

#### Interface web d'administration
- Tableau de bord complet accessible via navigateur
- Gestion multi-groupes
- Rapports et analytics
- Configuration des paramètres

## Architecture technique

### Technologies utilisées

#### Application mobile
- **Flutter 3.24.5** : Framework de développement cross-platform
- **Dart 3.5.4** : Langage de programmation
- **Firebase** : Backend as a Service pour l'authentification et la base de données
- **Google Maps SDK** : Intégration cartographique
- **Provider** : Gestion d'état réactive

#### Interface web d'administration
- **React 18** : Framework JavaScript pour l'interface utilisateur
- **Tailwind CSS** : Framework CSS utilitaire
- **Shadcn/UI** : Composants UI modernes
- **Vite** : Outil de build et développement

#### Services backend
- **Firebase Authentication** : Gestion sécurisée des utilisateurs
- **Cloud Firestore** : Base de données NoSQL en temps réel
- **Firebase Hosting** : Hébergement de l'interface web

### Structure du projet

```
omra_track/
├── lib/
│   ├── models/          # Modèles de données
│   ├── providers/       # Gestion d'état avec Provider
│   ├── screens/         # Écrans de l'application
│   ├── widgets/         # Composants réutilisables
│   ├── utils/           # Utilitaires et thèmes
│   └── main.dart        # Point d'entrée
├── android/             # Configuration Android
├── ios/                 # Configuration iOS
├── assets/              # Ressources (images, logos)
└── pubspec.yaml         # Dépendances Flutter

omra-track-admin/
├── src/
│   ├── components/      # Composants React
│   ├── assets/          # Ressources web
│   └── App.jsx          # Application principale
├── public/              # Fichiers statiques
└── package.json         # Dépendances Node.js
```

### Modèles de données

#### UserModel
```dart
class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String groupId;
  final bool isAdmin;
  final double? latitude;
  final double? longitude;
  final DateTime? lastLocationUpdate;
}
```

#### GroupModel
```dart
class GroupModel {
  final String id;
  final String name;
  final String description;
  final String adminId;
  final String qrCode;
  final List<String> memberIds;
  final DateTime createdAt;
  final bool isActive;
}
```

#### ContactModel
```dart
class ContactModel {
  final String id;
  final String name;
  final String phoneNumber;
  final String description;
  final ContactType type;
}
```

## Installation et configuration

### Prérequis

#### Environnement de développement
- Flutter SDK 3.24.5 ou supérieur
- Dart SDK 3.5.4 ou supérieur
- Android Studio ou VS Code avec extensions Flutter
- Xcode (pour le développement iOS sur macOS)
- Node.js 18+ (pour l'interface web)

#### Comptes et services
- Compte Google Cloud Platform avec APIs activées
- Projet Firebase configuré
- Clé API Google Maps
- Certificats de signature d'application

### Installation du projet

#### 1. Cloner le repository
```bash
git clone <repository-url>
cd omra_track
```

#### 2. Installer les dépendances Flutter
```bash
flutter pub get
```

#### 3. Configurer Firebase
```bash
# Installer Firebase CLI
npm install -g firebase-tools

# Se connecter à Firebase
firebase login

# Initialiser Firebase dans le projet
firebase init
```

#### 4. Installer l'interface web d'administration
```bash
cd omra-track-admin
npm install
```

### Configuration des clés API

#### Google Maps API
1. Créer un projet dans Google Cloud Console
2. Activer les APIs suivantes :
   - Maps SDK for Android
   - Maps SDK for iOS
   - Maps JavaScript API
   - Geocoding API
   - Places API

3. Créer une clé API et la configurer avec les restrictions appropriées

#### Configuration Android
Modifier `android/app/src/main/res/values/strings.xml` :
```xml
<string name="google_maps_key">VOTRE_CLE_API_GOOGLE_MAPS</string>
```

#### Configuration iOS
Modifier `ios/Runner/AppDelegate.swift` :
```swift
GMSServices.provideAPIKey("VOTRE_CLE_API_GOOGLE_MAPS")
```

### Configuration Firebase

#### 1. Créer un projet Firebase
1. Aller sur [Firebase Console](https://console.firebase.google.com)
2. Créer un nouveau projet
3. Activer Authentication et Firestore

#### 2. Configurer l'authentification
- Activer l'authentification par email/mot de passe
- Configurer les domaines autorisés

#### 3. Configurer Firestore
Créer les collections suivantes avec les règles de sécurité appropriées :

```javascript
// Règles Firestore
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Règles pour les utilisateurs
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      allow read: if request.auth != null && 
        exists(/databases/$(database)/documents/groups/$(resource.data.groupId)) &&
        request.auth.uid in get(/databases/$(database)/documents/groups/$(resource.data.groupId)).data.memberIds;
    }
    
    // Règles pour les groupes
    match /groups/{groupId} {
      allow read, write: if request.auth != null && 
        request.auth.uid == resource.data.adminId;
      allow read: if request.auth != null && 
        request.auth.uid in resource.data.memberIds;
    }
  }
}
```

#### 4. Télécharger les fichiers de configuration
- `google-services.json` pour Android (placer dans `android/app/`)
- `GoogleService-Info.plist` pour iOS (placer dans `ios/Runner/`)

## Guide d'utilisation

### Pour les voyageurs

#### Première utilisation

1. **Installation de l'application**
   - Télécharger l'APK fourni ou installer depuis le store
   - Autoriser l'installation d'applications tierces si nécessaire
   - Lancer l'application

2. **Création de compte**
   - Appuyer sur "S'inscrire" sur l'écran de connexion
   - Remplir les informations : nom, email, téléphone, mot de passe
   - Valider l'inscription

3. **Rejoindre un groupe**
   - Sur la page d'accueil, appuyer sur "Trouver mon groupe"
   - Choisir entre scanner le QR code ou saisir le code manuellement
   - Le code est fourni par votre guide au début du voyage

#### Utilisation quotidienne

1. **Vérifier sa position**
   - La géolocalisation se lance automatiquement après connexion
   - Autoriser l'accès à la localisation quand demandé
   - Votre position et celle du guide s'affichent sur la carte

2. **Contacter en cas d'urgence**
   - Appuyer sur "Numéros utiles" depuis la page d'accueil
   - Sélectionner le contact approprié
   - Appuyer sur l'icône téléphone pour appeler directement

3. **Suivre le groupe**
   - La distance avec le guide est affichée en temps réel
   - Une notification apparaît si vous vous éloignez trop
   - La carte se met à jour automatiquement toutes les 10 secondes

#### Gestion des paramètres

1. **Économie de batterie**
   - L'application optimise automatiquement l'utilisation GPS
   - Possibilité de désactiver temporairement la géolocalisation
   - Mode économie d'énergie disponible dans les paramètres

2. **Confidentialité**
   - Votre position n'est visible que par votre guide
   - Possibilité de quitter un groupe à tout moment
   - Données supprimées automatiquement après le voyage

### Pour les guides/administrateurs

#### Configuration initiale

1. **Accès administrateur**
   - Demander l'activation du statut administrateur
   - Se connecter avec les identifiants fournis
   - Accéder à l'interface d'administration

2. **Création d'un groupe**
   - Aller dans l'onglet "Administration" de l'application mobile
   - Appuyer sur "Créer un nouveau groupe"
   - Remplir le nom et la description du groupe
   - Noter le code QR généré automatiquement

#### Gestion quotidienne

1. **Ajout de membres**
   - Partager le code QR avec les voyageurs
   - Vérifier que tous les membres ont rejoint le groupe
   - Valider les demandes d'adhésion si nécessaire

2. **Surveillance du groupe**
   - Ouvrir la carte pour voir tous les membres
   - Vérifier régulièrement que personne ne s'éloigne
   - Contacter directement les membres si besoin

3. **Gestion des urgences**
   - Localiser rapidement un membre en difficulté
   - Coordonner les secours avec les autorités locales
   - Communiquer avec l'agence en cas de problème

#### Interface web d'administration

1. **Accès à l'interface**
   - Ouvrir un navigateur web
   - Aller à l'adresse fournie par l'agence
   - Se connecter avec les identifiants administrateur

2. **Tableau de bord**
   - Vue d'ensemble de tous les groupes
   - Statistiques en temps réel
   - Historique des positions

3. **Gestion avancée**
   - Création de rapports de voyage
   - Configuration des alertes
   - Gestion des utilisateurs et permissions

## Interface d'administration

### Fonctionnalités principales

#### Tableau de bord
L'interface web d'administration offre une vue complète sur tous les groupes et membres :

- **Statistiques en temps réel** : Nombre de membres connectés, groupes actifs, dernières mises à jour
- **Carte interactive** : Visualisation de tous les membres sur une carte unique
- **Filtres avancés** : Possibilité de filtrer par groupe, statut, ou période
- **Alertes automatiques** : Notifications en cas de problème ou d'éloignement

#### Gestion des groupes
- **Création rapide** : Interface simplifiée pour créer de nouveaux groupes
- **Codes QR** : Génération automatique et affichage des codes QR
- **Gestion des membres** : Ajout, suppression, et modification des informations membres
- **Historique** : Suivi complet de l'activité de chaque groupe

#### Rapports et analytics
- **Rapports de voyage** : Génération automatique de rapports détaillés
- **Statistiques d'utilisation** : Analyse de l'engagement et de l'utilisation
- **Données de géolocalisation** : Historique complet des déplacements
- **Export de données** : Possibilité d'exporter les données en différents formats

### Sécurité et permissions

#### Authentification
- **Connexion sécurisée** : Authentification à deux facteurs disponible
- **Sessions limitées** : Déconnexion automatique après inactivité
- **Audit trail** : Journalisation de toutes les actions administratives

#### Gestion des rôles
- **Super administrateur** : Accès complet à toutes les fonctionnalités
- **Administrateur de groupe** : Gestion limitée à ses groupes assignés
- **Guide** : Accès en lecture seule aux informations de son groupe

## Configuration Firebase

### Structure de la base de données

#### Collections Firestore

1. **users** : Informations des utilisateurs
```json
{
  "id": "string",
  "name": "string",
  "email": "string",
  "phone": "string",
  "groupId": "string",
  "isAdmin": "boolean",
  "latitude": "number",
  "longitude": "number",
  "lastLocationUpdate": "timestamp"
}
```

2. **groups** : Informations des groupes
```json
{
  "id": "string",
  "name": "string",
  "description": "string",
  "adminId": "string",
  "qrCode": "string",
  "memberIds": ["string"],
  "createdAt": "timestamp",
  "isActive": "boolean"
}
```

3. **contacts** : Numéros utiles configurables
```json
{
  "id": "string",
  "name": "string",
  "phoneNumber": "string",
  "description": "string",
  "type": "string"
}
```

#### Règles de sécurité détaillées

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
      // Un utilisateur peut lire et modifier ses propres données
      allow read, write: if request.auth != null && request.auth.uid == userId;
      
      // Les membres d'un groupe peuvent lire les données des autres membres
      allow read: if request.auth != null && 
        resource.data.groupId != "" && 
        isGroupMember(resource.data.groupId);
      
      // Les admins peuvent lire les données de tous les membres de leurs groupes
      allow read: if request.auth != null && 
        resource.data.groupId != "" && 
        isGroupAdmin(resource.data.groupId);
    }
    
    // Règles pour les groupes
    match /groups/{groupId} {
      // L'admin du groupe a tous les droits
      allow read, write: if isGroupAdmin(groupId);
      
      // Les membres peuvent lire les informations du groupe
      allow read: if isGroupMember(groupId);
      
      // Permettre la création de nouveaux groupes aux utilisateurs authentifiés
      allow create: if request.auth != null && 
        request.auth.uid == request.resource.data.adminId;
    }
    
    // Règles pour les contacts (lecture seule pour tous les utilisateurs authentifiés)
    match /contacts/{contactId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.isAdmin == true;
    }
  }
}
```

### Configuration des index

Pour optimiser les performances des requêtes, créer les index composites suivants :

1. **users** collection :
   - `groupId` (Ascending) + `lastLocationUpdate` (Descending)
   - `isAdmin` (Ascending) + `groupId` (Ascending)

2. **groups** collection :
   - `adminId` (Ascending) + `isActive` (Ascending)
   - `isActive` (Ascending) + `createdAt` (Descending)

### Sauvegarde et récupération

#### Configuration des sauvegardes automatiques
```bash
# Configurer les sauvegardes quotidiennes
gcloud firestore databases create --location=europe-west1 --type=firestore-native

# Planifier les exports automatiques
gcloud scheduler jobs create app-engine export-firestore \
  --schedule="0 2 * * *" \
  --target-service=firestore-export \
  --target-service-account=firestore-export@PROJECT_ID.iam.gserviceaccount.com
```

#### Procédure de récupération
1. Identifier la sauvegarde à restaurer
2. Créer un nouveau projet Firebase temporaire
3. Importer les données depuis la sauvegarde
4. Migrer les données vers le projet principal
5. Vérifier l'intégrité des données

## Déploiement

### Préparation des builds

#### Build Android (APK)
```bash
# Build de debug pour les tests
flutter build apk --debug

# Build de release pour la production
flutter build apk --release

# Build App Bundle pour Google Play Store
flutter build appbundle --release
```

#### Build iOS (IPA)
```bash
# Build pour les tests (nécessite un Mac)
flutter build ios --debug

# Build pour la production
flutter build ios --release

# Archiver pour l'App Store
flutter build ipa --release
```

### Configuration des certificats

#### Android
1. **Génération du keystore**
```bash
keytool -genkey -v -keystore omra-track-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias omra-track
```

2. **Configuration dans `android/key.properties`**
```properties
storePassword=VOTRE_MOT_DE_PASSE
keyPassword=VOTRE_MOT_DE_PASSE
keyAlias=omra-track
storeFile=../omra-track-key.jks
```

3. **Modification de `android/app/build.gradle`**
```gradle
android {
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
        }
    }
}
```

#### iOS
1. **Certificats de développement**
   - Créer un certificat de développement dans Apple Developer Portal
   - Télécharger et installer le certificat
   - Créer un profil de provisioning

2. **Certificats de distribution**
   - Créer un certificat de distribution pour l'App Store
   - Configurer le profil de provisioning de distribution
   - Signer l'application avec le certificat approprié

### Déploiement de l'interface web

#### Build de production
```bash
cd omra-track-admin
npm run build
```

#### Déploiement sur Firebase Hosting
```bash
# Initialiser Firebase Hosting
firebase init hosting

# Déployer
firebase deploy --only hosting
```

#### Configuration du domaine personnalisé
1. Ajouter un domaine personnalisé dans Firebase Console
2. Configurer les enregistrements DNS
3. Attendre la validation SSL automatique

### Distribution

#### Google Play Store
1. **Préparation**
   - Créer un compte développeur Google Play
   - Préparer les assets (icônes, captures d'écran, descriptions)
   - Configurer la fiche du store

2. **Upload**
   - Uploader l'App Bundle (.aab)
   - Configurer les tests internes/fermés
   - Soumettre pour révision

#### Apple App Store
1. **Préparation**
   - Créer un compte développeur Apple
   - Configurer App Store Connect
   - Préparer les métadonnées et assets

2. **Upload**
   - Utiliser Xcode ou Application Loader
   - Soumettre pour révision Apple
   - Gérer les retours de révision

#### Distribution directe (APK)
1. **Signature de l'APK**
   - Utiliser le keystore de production
   - Vérifier la signature avec `jarsigner`

2. **Distribution**
   - Héberger l'APK sur un serveur sécurisé
   - Fournir des instructions d'installation
   - Mettre en place un système de mise à jour

## Maintenance et support

### Monitoring et analytics

#### Firebase Analytics
Configuration des événements personnalisés pour suivre :
- Connexions utilisateur
- Utilisation des fonctionnalités
- Erreurs et crashes
- Performance de l'application

```dart
// Exemple de tracking d'événement
FirebaseAnalytics.instance.logEvent(
  name: 'group_joined',
  parameters: {
    'group_id': groupId,
    'user_type': userType,
    'join_method': 'qr_code',
  },
);
```

#### Crashlytics
Configuration pour le suivi des crashes :
```dart
// Initialisation dans main.dart
await Firebase.initializeApp();
FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

// Enregistrement d'erreurs personnalisées
FirebaseCrashlytics.instance.recordError(
  error,
  stackTrace,
  reason: 'Location update failed',
);
```

### Mises à jour

#### Stratégie de versioning
- **Version majeure** (X.0.0) : Changements incompatibles ou refonte majeure
- **Version mineure** (1.X.0) : Nouvelles fonctionnalités compatibles
- **Version patch** (1.0.X) : Corrections de bugs et améliorations mineures

#### Processus de mise à jour
1. **Développement et tests**
   - Développer les nouvelles fonctionnalités
   - Tests unitaires et d'intégration
   - Tests utilisateur en environnement de staging

2. **Préparation du déploiement**
   - Mise à jour du numéro de version
   - Génération des notes de version
   - Préparation des assets pour les stores

3. **Déploiement progressif**
   - Déploiement en test fermé (10% des utilisateurs)
   - Surveillance des métriques et feedback
   - Déploiement complet si aucun problème

#### Gestion des migrations de données
```dart
// Exemple de migration Firestore
class DataMigration {
  static Future<void> migrateToV2() async {
    final batch = FirebaseFirestore.instance.batch();
    
    // Migration des utilisateurs
    final users = await FirebaseFirestore.instance
        .collection('users')
        .where('version', isLessThan: 2)
        .get();
    
    for (var doc in users.docs) {
      batch.update(doc.reference, {
        'newField': 'defaultValue',
        'version': 2,
      });
    }
    
    await batch.commit();
  }
}
```

### Support utilisateur

#### Canaux de support
1. **Support intégré à l'application**
   - Bouton d'aide contextuelle
   - FAQ intégrée
   - Formulaire de contact

2. **Support externe**
   - Email de support dédié
   - Numéro de téléphone d'urgence
   - Documentation en ligne

#### Gestion des incidents
1. **Classification des incidents**
   - **Critique** : Application inutilisable, perte de données
   - **Majeur** : Fonctionnalité principale indisponible
   - **Mineur** : Problème cosmétique ou fonctionnalité secondaire

2. **Temps de réponse**
   - Critique : 1 heure
   - Majeur : 4 heures
   - Mineur : 24 heures

3. **Escalade**
   - Notification automatique de l'équipe technique
   - Implication du management si nécessaire
   - Communication proactive avec les utilisateurs affectés

### Sécurité

#### Audits de sécurité réguliers
- **Audit trimestriel** : Révision des permissions et accès
- **Audit annuel** : Évaluation complète par un tiers
- **Tests de pénétration** : Simulation d'attaques

#### Gestion des vulnérabilités
1. **Veille sécuritaire**
   - Surveillance des CVE pour les dépendances
   - Abonnement aux alertes de sécurité Flutter/Firebase
   - Participation aux communautés de sécurité

2. **Processus de correction**
   - Évaluation de l'impact
   - Développement du correctif
   - Tests de sécurité
   - Déploiement d'urgence si nécessaire

#### Conformité RGPD
- **Consentement explicite** pour la géolocalisation
- **Droit à l'oubli** : Suppression des données sur demande
- **Portabilité des données** : Export des données personnelles
- **Notification des violations** : Processus de notification en cas de faille

## FAQ

### Questions générales

**Q : L'application fonctionne-t-elle hors ligne ?**
R : L'application nécessite une connexion internet pour la synchronisation en temps réel. Cependant, les dernières positions connues sont conservées localement et l'application peut fonctionner en mode dégradé pendant de courtes périodes sans connexion.

**Q : Quelle est la précision de la géolocalisation ?**
R : La précision dépend de plusieurs facteurs (signal GPS, conditions météo, environnement urbain). En conditions normales, la précision est de 3-5 mètres. Dans les zones denses comme La Mecque, elle peut être réduite à 10-15 mètres.

**Q : L'application consomme-t-elle beaucoup de batterie ?**
R : L'application est optimisée pour minimiser la consommation. Le GPS est utilisé intelligemment avec des intervalles adaptatifs. En utilisation normale, l'impact sur la batterie est d'environ 10-15% par jour.

**Q : Combien de membres peuvent rejoindre un groupe ?**
R : Techniquement, il n'y a pas de limite stricte. Cependant, pour des raisons de performance et d'utilisabilité, nous recommandons un maximum de 50 membres par groupe.

### Questions techniques

**Q : Comment changer les numéros utiles ?**
R : Les numéros utiles peuvent être modifiés par un administrateur via l'interface web. Les changements sont synchronisés automatiquement sur toutes les applications mobiles.

**Q : Que faire si un membre n'apparaît pas sur la carte ?**
R : Vérifiez d'abord que le membre a autorisé la géolocalisation et qu'il a une connexion internet. Si le problème persiste, demandez-lui de redémarrer l'application ou de se déconnecter/reconnecter.

**Q : Comment récupérer un code QR perdu ?**
R : L'administrateur du groupe peut afficher le code QR à tout moment via l'interface d'administration. Il peut également le partager par message ou email.

**Q : L'application est-elle compatible avec tous les téléphones ?**
R : L'application est compatible avec :
- Android 5.0 (API 21) et supérieur
- iOS 11.0 et supérieur
- Téléphones avec GPS intégré
- Connexion internet (WiFi ou données mobiles)

### Dépannage

**Q : L'application se ferme de manière inattendue**
R : 
1. Redémarrez l'application
2. Vérifiez que vous avez la dernière version
3. Redémarrez votre téléphone
4. Si le problème persiste, contactez le support avec les détails de votre appareil

**Q : La géolocalisation ne fonctionne pas**
R :
1. Vérifiez que la géolocalisation est activée dans les paramètres du téléphone
2. Autorisez l'accès à la localisation pour l'application Omra Track
3. Assurez-vous d'être à l'extérieur ou près d'une fenêtre
4. Redémarrez l'application

**Q : Je ne reçois pas les notifications**
R :
1. Vérifiez que les notifications sont autorisées pour l'application
2. Vérifiez les paramètres "Ne pas déranger" de votre téléphone
3. Assurez-vous d'avoir une connexion internet stable

### Support et contact

**Email de support** : support@omratrack.com
**Téléphone d'urgence** : +33 1 XX XX XX XX
**Documentation en ligne** : https://docs.omratrack.com
**Heures de support** : 24h/24 pendant les périodes de pèlerinage, 9h-18h en temps normal

---

*Cette documentation est maintenue par l'équipe technique d'Omra Track. Dernière mise à jour : Juillet 2025*

