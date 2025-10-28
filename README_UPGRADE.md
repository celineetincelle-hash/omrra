# 🕋 OMRA TRACK - MISE À NIVEAU COMPLÈTE

## Version: 1.0 - Assistant Complet pour Pèlerins Seniors

---

## 📋 RÉSUMÉ DES MODIFICATIONS

Ce projet a été enrichi avec de nouvelles fonctionnalités pour en faire un assistant complet pour les pèlerins seniors effectuant la Omra. Toutes les modifications respectent le design et la structure existants.

---

## ✨ NOUVELLES FONCTIONNALITÉS

### 1. 🌐 Support Multilingue (RTL)
- **Langue par défaut**: Arabe (RTL)
- **Langues supportées**: Arabe, Français, Anglais
- **Fichiers de traduction**: `assets/langs/ar.json`, `fr.json`, `en.json`
- **Sélection de langue**: Menu déroulant dans l'AppBar

### 2. 🩺 Dashboard Santé
- Surveillance des signes vitaux:
  - Fréquence cardiaque
  - Niveau d'oxygène
  - Pas quotidiens
  - Tension artérielle
  - Température corporelle
- Graphiques d'historique (7 jours)
- Alertes vocales en cas de valeurs anormales
- **Fichiers**: `lib/features/health/`

### 3. 💊 Gestion des Médicaments
- CRUD complet (Créer, Lire, Modifier, Supprimer)
- Rappels programmables avec notifications locales
- Stockage local avec Hive
- Alertes vocales en arabe: "حان وقت الدواء"
- **Fichiers**: `lib/features/medication/`

### 4. 🕌 Heures de Prière
- Calcul automatique basé sur la position GPS
- Notifications pour chaque prière
- Direction de la Qibla
- Affichage de la prochaine prière
- **Fichiers**: `lib/features/prayer/`

### 5. 🗣️ Assistant Vocal Arabe
- Synthèse vocale (Text-to-Speech)
- Reconnaissance vocale (Speech-to-Text)
- Commandes vocales:
  - "أين أنا؟" → Ouvre la carte
  - "ما الوقت؟" → Annonce l'heure
  - "وقت الصلاة؟" → Ouvre les heures de prière
- **Fichiers**: `lib/features/assistant/`

### 6. ☎️ Numéros d'Urgence
- Contacts d'urgence saoudiens:
  - Ambulance: 997
  - Police: 999
  - Défense Civile: 998
  - Ministère du Hajj: 8004304444
- Bouton SOS avec appel direct
- Partage de localisation en temps réel
- **Fichiers**: `lib/features/emergency/`

### 7. 👥 Interface Senior-Friendly
- Police large (Noto Kufi Arabic)
- Contraste élevé
- 4 gros boutons sur l'accueil:
  1. 🕋 Direction vers la mosquée
  2. 💊 Médicaments et rappels
  3. ❤️ Santé et conseils
  4. ☎️ Numéros d'urgence
- **Fichier**: `lib/screens/home_screen_new.dart`

---

## 📦 NOUVELLES DÉPENDANCES

Les dépendances suivantes ont été ajoutées dans `pubspec.yaml`:

```yaml
# Notifications locales
flutter_local_notifications: ^17.1.2

# Base de données locale
sqflite: ^2.3.3
hive: ^2.2.3
hive_flutter: ^1.1.0

# Graphiques
fl_chart: ^0.66.2

# Santé
health: ^10.2.0

# Heures de prière
adhan: ^2.0.1

# Assistant vocal
flutter_tts: ^4.0.2
speech_to_text: ^6.6.2

# Internationalisation
intl: ^0.19.0
flutter_localizations: sdk: flutter

# Autres
path_provider: ^2.1.4
shared_preferences: ^2.3.2
timezone: ^0.9.4
```

---

## 🗂️ NOUVELLE STRUCTURE

```
lib/
├── features/
│   ├── health/
│   │   ├── health_service.dart
│   │   └── health_dashboard_page.dart
│   ├── medication/
│   │   ├── medication_service.dart
│   │   ├── medication_list_page.dart
│   │   └── medication_form_page.dart
│   ├── prayer/
│   │   ├── prayer_service.dart
│   │   └── prayer_times_page.dart
│   ├── assistant/
│   │   └── voice_assistant_service.dart
│   ├── emergency/
│   │   └── emergency_contacts_page.dart
│   └── tracking/
│       (existant, à compléter)
├── models/
│   ├── health_data_model.dart
│   ├── medication_model.dart
│   └── (modèles existants)
├── providers/
│   ├── health_provider.dart
│   ├── medication_provider.dart
│   ├── prayer_provider.dart
│   ├── voice_assistant_provider.dart
│   ├── language_provider.dart
│   └── (providers existants)
├── services/
│   ├── localization_service.dart
│   └── (services existants)
├── utils/
│   ├── saudi_contacts.dart
│   └── (utils existants)
└── screens/
    ├── home_screen_new.dart (nouvelle interface)
    └── (écrans existants)

assets/
├── langs/
│   ├── ar.json
│   ├── fr.json
│   └── en.json
├── fonts/
│   ├── NotoKufiArabic-Regular.ttf (à télécharger)
│   └── NotoKufiArabic-Bold.ttf (à télécharger)
├── audio/
│   └── (fichiers audio optionnels)
└── images/
    └── (images existantes)
```

---

## 🔐 PERMISSIONS ANDROID

Les permissions suivantes ont été ajoutées dans `AndroidManifest.xml`:

```xml
<!-- Santé et activité -->
<uses-permission android:name="android.permission.ACTIVITY_RECOGNITION" />

<!-- Notifications -->
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />
<uses-permission android:name="android.permission.USE_EXACT_ALARM" />

<!-- Assistant vocal -->
<uses-permission android:name="android.permission.RECORD_AUDIO" />

<!-- Appels d'urgence -->
<uses-permission android:name="android.permission.CALL_PHONE" />
```

---

## 🚀 INSTALLATION ET EXÉCUTION

### 1. Télécharger les polices
Téléchargez **Noto Kufi Arabic** depuis Google Fonts:
https://fonts.google.com/noto/specimen/Noto+Kufi+Arabic

Placez les fichiers dans `assets/fonts/`:
- `NotoKufiArabic-Regular.ttf`
- `NotoKufiArabic-Bold.ttf`

### 2. Installer les dépendances
```bash
flutter pub get
```

### 3. Générer les adaptateurs Hive (si nécessaire)
```bash
flutter packages pub run build_runner build
```

### 4. Exécuter l'application
```bash
flutter run
```

---

## 📱 NAVIGATION

### Ancienne route (conservée)
- `/home` → `HomeScreen` (interface originale)

### Nouvelle route (recommandée)
- `/home` → `HomeScreenNew` (interface senior-friendly)

**Note**: Le fichier `main.dart` a été mis à jour pour utiliser `HomeScreenNew` par défaut.

---

## 🎨 DESIGN

Le design existant a été **entièrement préservé**:
- Couleur primaire: Vert (`#2E5D31`)
- Couleur secondaire: Or (`#D4AF37`)
- Police: Noto Kufi Arabic (pour l'arabe)
- Style: Moderne avec coins arrondis

---

## 🧪 TESTS

### Fonctionnalités à tester:

1. **Changement de langue**: Tester ar/fr/en
2. **Dashboard santé**: Vérifier les données et graphiques
3. **Médicaments**: Ajouter, modifier, supprimer
4. **Notifications**: Tester les rappels de médicaments
5. **Heures de prière**: Vérifier le calcul basé sur GPS
6. **Assistant vocal**: Tester reconnaissance et synthèse
7. **Urgences**: Tester les appels et partage de localisation

---

## 📝 NOTES IMPORTANTES

### 1. Données de santé
L'application utilise le package `health` qui nécessite:
- **Android**: Google Fit ou Samsung Health installé
- **iOS**: HealthKit activé

Si aucune donnée n'est disponible, des données de test (mock) sont affichées.

### 2. Notifications
Les notifications nécessitent:
- Permission utilisateur (demandée au premier lancement)
- Configuration du canal de notification (déjà fait)

### 3. Assistant vocal
- **Android**: Fonctionne avec Google Speech Services
- **iOS**: Fonctionne avec Siri Speech Recognition
- Nécessite une connexion Internet pour la reconnaissance vocale

### 4. Firebase
Le projet utilise toujours Firebase pour:
- Authentification
- Firestore (groupes, contacts)
- Configuration existante préservée

---

## 🔄 MIGRATION

Pour migrer de l'ancienne version:

1. **Sauvegarder** les données Firebase existantes
2. **Remplacer** les fichiers du projet
3. **Exécuter** `flutter pub get`
4. **Télécharger** les polices arabes
5. **Tester** toutes les fonctionnalités

---

## 🐛 DÉPANNAGE

### Problème: Erreur de compilation Hive
**Solution**: Exécutez `flutter packages pub run build_runner build --delete-conflicting-outputs`

### Problème: Police arabe non affichée
**Solution**: Vérifiez que les fichiers `.ttf` sont dans `assets/fonts/` et que `pubspec.yaml` les référence

### Problème: Notifications ne fonctionnent pas
**Solution**: Vérifiez les permissions dans les paramètres de l'appareil

### Problème: Assistant vocal ne répond pas
**Solution**: Vérifiez la permission microphone et la connexion Internet

---

## 📞 SUPPORT

Pour toute question ou problème:
1. Consultez la documentation Flutter: https://flutter.dev
2. Vérifiez les issues GitHub des packages utilisés
3. Contactez l'équipe de développement

---

## 📄 LICENCE

Ce projet est destiné à un usage privé pour l'agence de voyage Omra.

---

## 👥 AUTEURS

- **Développement initial**: Équipe Omra Track
- **Mise à niveau**: sam / ChatGPT (pour Manus)
- **Version**: 1.0 - Octobre 2025

---

## 🎯 PROCHAINES ÉTAPES

### Fonctionnalités suggérées pour v2.0:
- [ ] Intégration complète de l'assistant vocal dans toutes les pages
- [ ] Synchronisation des données de santé avec le cloud
- [ ] Partage de localisation en temps réel avec les proches
- [ ] Historique des médicaments pris
- [ ] Rappels de prières personnalisables
- [ ] Mode hors ligne amélioré
- [ ] Support de plus de langues (Urdu, Indonésien)

---

**Bonne utilisation de Omra Track! 🕋**
