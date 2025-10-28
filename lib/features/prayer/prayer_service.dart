import 'package:adhan_dart/adhan_dart.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class PrayerService {
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(initSettings);
  }

  Future<PrayerTimes?> getPrayerTimes({Position? position}) async {
    try {
      final currentPosition = position ?? await Geolocator.getCurrentPosition();

      final coordinates = Coordinates(
        currentPosition.latitude,
        currentPosition.longitude,
      );

      final params = CalculationMethod.muslimWorldLeague(); // returns CalculationParameters
      params.madhab = Madhab.shafi;

      final prayerTimes = PrayerTimes(
        coordinates: coordinates,
        calculationParameters: params,
        date: DateComponents.from(DateTime.now()),
      );

      return prayerTimes;
    } catch (e) {
      print('Error calculating prayer times: $e');
      return null;
    }
  }

  Future<double> getQiblaDirection(Position position) async {
    try {
      final coordinates = Coordinates(position.latitude, position.longitude);
      return Qibla.coordinatesToQibla(coordinates); // static method
    } catch (e) {
      print('Error calculating Qibla direction: $e');
      return 0.0;
    }
  }
}
