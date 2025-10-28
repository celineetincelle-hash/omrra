import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:omra_track/providers/location_provider.dart';
import 'package:omra_track/providers/auth_provider.dart';
import 'package:omra_track/providers/group_provider.dart';

class MapScreen extends StatefulWidget {
  final String groupId;

  const MapScreen({super.key, required this.groupId});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _initializeLocation();
      }
    });
  }

  Future<void> _initializeLocation() async {
    final locationProvider = Provider.of<LocationProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final groupProvider = Provider.of<GroupProvider>(context, listen: false);

    // Demander les permissions de localisation
    bool permissionGranted = await locationProvider.requestLocationPermission();
    if (permissionGranted) {
      // Commencer le suivi de localisation
      await locationProvider.getCurrentLocation();
      locationProvider.startLocationTracking(widget.groupId);
      
      // Charger les données du groupe si l'utilisateur en fait partie
      if (authProvider.currentUser?.groupId.isNotEmpty == true) {
        await groupProvider.loadGroupData(authProvider.currentUser!.groupId);
      }
    }
  }

  @override
  void dispose() {
    final locationProvider = Provider.of<LocationProvider>(context, listen: false);
    locationProvider.stopLocationTracking();
    super.dispose();
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  void _updateMarkers(LocationProvider locationProvider) {
    _markers.clear();

    // Marqueur pour la position actuelle
    if (locationProvider.currentPosition != null) {
      _markers.add(
        Marker(
          markerId: const MarkerId('current_user'),
          position: LatLng(
            locationProvider.currentPosition!.latitude,
            locationProvider.currentPosition!.longitude,
          ),
          infoWindow: const InfoWindow(title: 'Ma position'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        ),
      );
    }

    // Marqueur pour l'admin/guide
    if (locationProvider.guidePosition != null) {
      _markers.add(
        Marker(
          markerId: const MarkerId('guide'),
          position: LatLng(
            locationProvider.guidePosition!.latitude,
            locationProvider.guidePosition!.longitude,
          ),
          infoWindow: const InfoWindow(title: 'Guide'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
      );
    }

    // Marqueurs pour les appareils GPS
    for (var device in locationProvider.gpsDevices) {
      if (device.latitude != null && device.longitude != null) {
        _markers.add(
          Marker(
            markerId: MarkerId('gps_${device.id}'),
            position: LatLng(device.latitude!, device.longitude!),
            infoWindow: InfoWindow(
              title: device.deviceName,
              snippet: 'Appareil GPS - ${device.isOnline == true ? "En ligne" : "Hors ligne"}',
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Carte du groupe'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: () {
              final locationProvider = Provider.of<LocationProvider>(context, listen: false);
              locationProvider.getCurrentLocation();
            },
          ),
        ],
      ),
      body: Consumer<LocationProvider>(
        builder: (context, locationProvider, child) {
          _updateMarkers(locationProvider);

          if (locationProvider.currentPosition == null) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Récupération de votre position...'),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Informations sur le groupe
              Container(
                padding: const EdgeInsets.all(16),
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                child: Row(
                  children: [
                    const Icon(Icons.group),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Groupe: ${widget.groupId}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            'Membres connectés: ${locationProvider.gpsDevices.length + 1}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Carte
              Expanded(
                child: GoogleMap(
                  onMapCreated: _onMapCreated,
                  initialCameraPosition: CameraPosition(
                    target: LatLng(
                      locationProvider.currentPosition!.latitude,
                      locationProvider.currentPosition!.longitude,
                    ),
                    zoom: 15,
                  ),
                  markers: _markers,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                ),
              ),
              // Informations sur les alertes
              if (locationProvider.alerts.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.orange.withOpacity(0.1),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Alertes actives: ${locationProvider.alerts.where((alert) => !alert.isResolved).length}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.orange[800],
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...locationProvider.alerts
                          .where((alert) => !alert.isResolved)
                          .take(3)
                          .map((alert) => Text(
                                '• ${alert.message}',
                                style: Theme.of(context).textTheme.bodySmall,
                              )),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

