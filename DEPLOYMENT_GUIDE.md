# Guide de déploiement Omra Track

## Checklist de pré-déploiement

### Configuration requise
- [ ] Projet Firebase configuré et testé
- [ ] Clés API Google Maps configurées
- [ ] Certificats de signature générés (Android/iOS)
- [ ] Variables d'environnement configurées
- [ ] Tests complets effectués
- [ ] Documentation à jour

### Environnements
- [ ] Environnement de développement fonctionnel
- [ ] Environnement de staging configuré
- [ ] Environnement de production prêt

## Déploiement de l'application mobile

### 1. Préparation des builds

#### Android (APK/AAB)

```bash
# Nettoyer le projet
flutter clean
flutter pub get

# Build APK de debug pour tests
flutter build apk --debug

# Build APK de release
flutter build apk --release

# Build App Bundle pour Google Play Store (recommandé)
flutter build appbundle --release
```

**Fichiers générés :**
- APK debug : `build/app/outputs/flutter-apk/app-debug.apk`
- APK release : `build/app/outputs/flutter-apk/app-release.apk`
- App Bundle : `build/app/outputs/bundle/release/app-release.aab`

#### iOS (IPA)

```bash
# Build iOS (nécessite macOS et Xcode)
flutter build ios --release

# Générer l'archive IPA
flutter build ipa --release
```

**Fichier généré :**
- IPA : `build/ios/ipa/omra_track.ipa`

### 2. Tests de validation

#### Tests automatisés
```bash
# Tests unitaires
flutter test

# Tests d'intégration
flutter drive --target=test_driver/app.dart
```

#### Tests manuels
- [ ] Installation sur appareils de test
- [ ] Test de toutes les fonctionnalités principales
- [ ] Test de la géolocalisation
- [ ] Test des notifications
- [ ] Test de la connectivité réseau
- [ ] Test de la performance

### 3. Distribution

#### Distribution directe (APK)

1. **Hébergement sécurisé**
```bash
# Copier l'APK vers le serveur
scp build/app/outputs/flutter-apk/app-release.apk user@server:/var/www/downloads/

# Générer un lien de téléchargement sécurisé
echo "https://votre-domaine.com/downloads/omra-track-v1.0.0.apk"
```

2. **Instructions pour les utilisateurs**
```
1. Télécharger l'APK depuis le lien fourni
2. Autoriser l'installation d'applications tierces
3. Installer l'APK
4. Ouvrir l'application et créer un compte
```

#### Google Play Store

1. **Préparation**
- Créer un compte développeur Google Play (25$ unique)
- Préparer les assets (icônes, captures d'écran, descriptions)
- Configurer la fiche du store

2. **Upload**
```bash
# Utiliser l'App Bundle pour un déploiement optimal
# Fichier à uploader : build/app/outputs/bundle/release/app-release.aab
```

3. **Configuration du store**
- Titre : "Omra Track - Géolocalisation de Groupe"
- Description courte : "Restez connecté avec votre groupe pendant le pèlerinage"
- Catégorie : Voyage et infos locales
- Classification du contenu : Tout public

#### Apple App Store

1. **Préparation**
- Compte développeur Apple (99$/an)
- Certificats de distribution configurés
- App Store Connect configuré

2. **Upload via Xcode**
```bash
# Archiver l'application
flutter build ipa --release

# Uploader via Xcode ou Application Loader
```

3. **Révision Apple**
- Temps de révision : 1-7 jours
- Répondre aux éventuelles demandes de clarification
- Publier après approbation

## Déploiement de l'interface web

### 1. Build de production

```bash
cd omra-track-admin

# Installer les dépendances
npm install

# Build de production
npm run build
```

### 2. Déploiement Firebase Hosting

```bash
# Initialiser Firebase Hosting (si pas déjà fait)
firebase init hosting

# Déployer
firebase deploy --only hosting

# Déploiement avec message personnalisé
firebase deploy --only hosting -m "Version 1.0.0 - Lancement initial"
```

### 3. Configuration du domaine personnalisé

1. **Ajouter un domaine dans Firebase Console**
2. **Configurer les enregistrements DNS**
```
Type: A
Nom: admin
Valeur: 151.101.1.195, 151.101.65.195

Type: CNAME
Nom: admin
Valeur: omra-track-admin.web.app
```

3. **Attendre la validation SSL** (peut prendre jusqu'à 24h)

### 4. Variables d'environnement de production

Créer `.env.production` :
```env
VITE_FIREBASE_API_KEY=votre-api-key-production
VITE_FIREBASE_AUTH_DOMAIN=omra-track-prod.firebaseapp.com
VITE_FIREBASE_PROJECT_ID=omra-track-prod
VITE_FIREBASE_STORAGE_BUCKET=omra-track-prod.appspot.com
VITE_FIREBASE_MESSAGING_SENDER_ID=123456789
VITE_FIREBASE_APP_ID=1:123456789:web:abcdef123456
VITE_APP_VERSION=1.0.0
VITE_APP_ENV=production
```

## Configuration de production

### 1. Sécurité Firebase

#### Règles Firestore de production
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Règles strictes pour la production
    function isAuthenticated() {
      return request.auth != null;
    }
    
    function isOwner(userId) {
      return isAuthenticated() && request.auth.uid == userId;
    }
    
    function isGroupMember(groupId) {
      return isAuthenticated() && 
        request.auth.uid in get(/databases/$(database)/documents/groups/$(groupId)).data.memberIds;
    }
    
    function isGroupAdmin(groupId) {
      return isAuthenticated() && 
        request.auth.uid == get(/databases/$(database)/documents/groups/$(groupId)).data.adminId;
    }
    
    match /users/{userId} {
      allow read, write: if isOwner(userId);
      allow read: if resource.data.groupId != "" && isGroupMember(resource.data.groupId);
      allow read: if resource.data.groupId != "" && isGroupAdmin(resource.data.groupId);
    }
    
    match /groups/{groupId} {
      allow read, write: if isGroupAdmin(groupId);
      allow read: if isGroupMember(groupId);
      allow create: if isAuthenticated() && request.auth.uid == request.resource.data.adminId;
    }
    
    match /contacts/{contactId} {
      allow read: if isAuthenticated();
      allow write: if isAuthenticated() && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.isAdmin == true;
    }
  }
}
```

#### Configuration Authentication
- Activer uniquement les méthodes de connexion nécessaires
- Configurer les domaines autorisés
- Activer la vérification email si nécessaire

### 2. Monitoring et analytics

#### Firebase Analytics
```dart
// Configuration dans main.dart
await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);
await FirebaseAnalytics.instance.setUserId(user.uid);
```

#### Crashlytics
```dart
// Configuration des rapports de crash
FlutterError.onError = (errorDetails) {
  FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
};

PlatformDispatcher.instance.onError = (error, stack) {
  FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
  return true;
};
```

### 3. Performance

#### Optimisations Flutter
```yaml
# pubspec.yaml - Configuration de release
flutter:
  assets:
    - assets/images/
  
# Optimisations de build
android:
  build:
    shrinkResources: true
    minifyEnabled: true
```

#### Optimisations web
```javascript
// Configuration Vite pour la production
export default defineConfig({
  build: {
    minify: 'terser',
    rollupOptions: {
      output: {
        manualChunks: {
          vendor: ['react', 'react-dom'],
          firebase: ['firebase/app', 'firebase/auth', 'firebase/firestore']
        }
      }
    }
  }
});
```

## Surveillance post-déploiement

### 1. Métriques à surveiller

#### Application mobile
- Taux de crash
- Temps de démarrage
- Utilisation de la batterie
- Précision de la géolocalisation
- Taux de rétention utilisateur

#### Interface web
- Temps de chargement
- Taux d'erreur
- Utilisation des fonctionnalités
- Performance des requêtes Firebase

### 2. Alertes automatiques

#### Configuration Firebase Alerts
```javascript
// Exemple d'alerte Crashlytics
{
  "alertType": "crashlytics",
  "threshold": "5%",
  "timeWindow": "1h",
  "notification": {
    "email": ["admin@omratrack.com"],
    "slack": "#alerts"
  }
}
```

#### Monitoring personnalisé
```dart
// Métriques personnalisées
FirebaseAnalytics.instance.logEvent(
  name: 'location_accuracy',
  parameters: {
    'accuracy_meters': accuracy,
    'user_group': groupId,
  },
);
```

### 3. Processus de mise à jour

#### Mise à jour mobile
1. **Développement et tests**
2. **Incrémentation de version** dans `pubspec.yaml`
3. **Build et signature**
4. **Tests de validation**
5. **Déploiement progressif** (10% → 50% → 100%)
6. **Surveillance des métriques**

#### Mise à jour web
1. **Build de production**
2. **Tests en staging**
3. **Déploiement Firebase**
4. **Vérification du fonctionnement**
5. **Rollback si nécessaire**

## Sauvegarde et récupération

### 1. Sauvegarde automatique

#### Configuration des exports Firestore
```bash
# Script de sauvegarde quotidienne
gcloud firestore export gs://omra-track-backups/$(date +%Y-%m-%d) \
  --project=omra-track-prod \
  --async
```

#### Sauvegarde des assets
```bash
# Sauvegarde des builds et certificats
tar -czf omra-track-backup-$(date +%Y%m%d).tar.gz \
  build/ \
  android/app/omra-track-key.jks \
  ios/certificates/ \
  .env.production
```

### 2. Plan de récupération

#### Procédure en cas de problème majeur
1. **Évaluation de l'impact**
2. **Communication aux utilisateurs**
3. **Rollback vers la version précédente**
4. **Investigation et correction**
5. **Tests et redéploiement**
6. **Post-mortem et amélioration**

## Support utilisateur

### 1. Canaux de support

#### Support intégré
- Bouton d'aide dans l'application
- FAQ contextuelle
- Formulaire de contact

#### Support externe
- Email : support@omratrack.com
- Téléphone : +33 1 XX XX XX XX
- Documentation : https://docs.omratrack.com

### 2. Gestion des incidents

#### Classification
- **P0 - Critique** : Application inutilisable (résolution < 1h)
- **P1 - Majeur** : Fonctionnalité principale affectée (résolution < 4h)
- **P2 - Mineur** : Problème cosmétique (résolution < 24h)

#### Processus d'escalade
1. **Détection** (monitoring automatique ou rapport utilisateur)
2. **Triage** (classification et assignation)
3. **Investigation** (analyse et diagnostic)
4. **Résolution** (correction et déploiement)
5. **Communication** (mise à jour des utilisateurs)
6. **Post-mortem** (analyse et prévention)

## Checklist de déploiement final

### Avant le déploiement
- [ ] Tous les tests passent
- [ ] Configuration de production validée
- [ ] Certificats et clés configurés
- [ ] Monitoring et alertes activés
- [ ] Plan de rollback préparé
- [ ] Équipe de support informée

### Pendant le déploiement
- [ ] Déploiement progressif activé
- [ ] Métriques surveillées en temps réel
- [ ] Tests de fumée effectués
- [ ] Communication aux utilisateurs

### Après le déploiement
- [ ] Vérification du fonctionnement complet
- [ ] Surveillance des métriques 24h
- [ ] Collecte des retours utilisateurs
- [ ] Documentation mise à jour
- [ ] Post-mortem si nécessaire

---

*Guide de déploiement Omra Track v1.0 - Juillet 2025*

