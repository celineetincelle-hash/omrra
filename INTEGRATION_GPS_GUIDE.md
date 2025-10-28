# Guide d'intégration des appareils GPS pour Omra Track

## Vue d'ensemble

L'application Omra Track a été étendue pour supporter l'intégration d'appareils GPS dédiés, notamment les montres connectées pour seniors. Cette fonctionnalité permet un suivi en temps réel des membres du groupe sans qu'ils aient besoin d'utiliser un smartphone.

## Architecture de l'intégration

### 1. Plateforme GPS-Trace
- **Service utilisé** : GPS-Trace (https://gps-trace.com)
- **API** : REST API v1
- **Authentification** : Token d'accès
- **Fréquence de mise à jour** : 10 secondes

### 2. Appareils compatibles recommandés
- **Wonlex Senior GPS Watch** : Montre GPS 4G pour seniors
- **Fonctionnalités** : GPS, Wi-Fi, LBS, 4G, SOS, détection de chute
- **Prix** : 30-60€ sur AliExpress
- **Autonomie** : 1-2 jours selon l'utilisation

## Configuration technique

### 1. Modèles de données

#### GpsDeviceModel
```dart
class GpsDeviceModel {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final DateTime lastUpdate;
  final String status;
  final double batteryLevel;
  final String userId;
}
```

#### AlertModel
```dart
class AlertModel {
  final String id;
  final String deviceId;
  final String type; // "SOS", "LOW_BATTERY", "GEOFENCE"
  final String message;
  final DateTime timestamp;
  final bool isResolved;
}
```

### 2. Service GPS-Trace

Le service `GpsTraceService` gère :
- Récupération des positions des appareils
- Gestion des alertes SOS
- Surveillance de l'état des batteries
- Vérification des zones de sécurité (geofencing)

### 3. Intégration dans l'application

#### LocationProvider
- Récupération automatique des positions toutes les 10 secondes
- Gestion des alertes en temps réel
- Calcul des distances et formatage

#### Interface utilisateur
- Affichage des appareils GPS sur la carte
- Marqueurs différenciés pour smartphones vs appareils GPS
- Panneau d'alertes dans l'interface admin

## Configuration d'un appareil GPS

### 1. Configuration de la montre Wonlex
1. Insérer une carte SIM 4G active
2. Configurer l'APN de l'opérateur
3. Paramétrer l'envoi des données vers GPS-Trace
4. Associer l'appareil à un utilisateur dans Omra Track

### 2. Configuration GPS-Trace
1. Créer un compte sur GPS-Trace
2. Ajouter l'appareil à la plateforme
3. Configurer les paramètres de géolocalisation
4. Obtenir le token d'API

### 3. Configuration Omra Track
1. Ajouter le token GPS-Trace dans `Constants.dart`
2. Associer l'ID de l'appareil à un membre du groupe
3. Tester la réception des données

## Utilisation

### Pour les seniors
1. Porter la montre en permanence
2. Charger quotidiennement
3. Appuyer sur le bouton SOS en cas d'urgence
4. Aucune manipulation smartphone requise

### Pour les guides/admins
1. Visualiser toutes les positions sur la carte
2. Recevoir les alertes SOS instantanément
3. Surveiller l'état des batteries
4. Gérer les zones de sécurité

## Avantages de cette solution

### Sécurité renforcée
- Suivi 24/7 sans intervention de l'utilisateur
- Alertes SOS instantanées
- Détection de chute automatique
- Géolocalisation précise (GPS + Wi-Fi + LBS)

### Simplicité d'utilisation
- Aucune compétence technique requise
- Interface minimale sur la montre
- Autonomie de 1-2 jours
- Résistance à l'eau

### Intégration transparente
- Données centralisées dans Omra Track
- Même interface pour tous les types d'appareils
- Alertes unifiées
- Historique des positions

## Coûts estimés

### Matériel
- Montre Wonlex : 30-60€ par unité
- Carte SIM 4G : 10-20€/mois par appareil

### Services
- GPS-Trace : Variable selon le nombre d'appareils
- Hébergement Firebase : Inclus dans le plan existant

### Total par senior
- Coût initial : 40-80€
- Coût mensuel : 10-30€

## Maintenance et support

### Surveillance quotidienne
- Vérifier l'état des batteries
- Contrôler la réception des données
- Résoudre les alertes

### Maintenance préventive
- Mise à jour des firmwares
- Nettoyage des appareils
- Remplacement des cartes SIM si nécessaire

### Support utilisateur
- Formation basique sur l'utilisation
- Assistance en cas de problème
- Remplacement d'urgence si nécessaire

## Évolutions futures possibles

### Fonctionnalités avancées
- Surveillance de la santé (rythme cardiaque, tension)
- Rappels de médicaments
- Communication vocale bidirectionnelle
- Traduction automatique

### Intégration étendue
- Support d'autres marques d'appareils
- API directe avec les fabricants
- Plateforme de gestion multi-agences
- Analyse prédictive des comportements

Cette intégration transforme Omra Track en une solution complète de sécurité pour les pèlerinages, adaptée aux besoins spécifiques des seniors et de leurs accompagnateurs.

