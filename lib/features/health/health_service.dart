import 'package:health/health.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:omra_track/models/health_data_model.dart';

class HealthService {
  final Health _health = Health();

  static final List<HealthDataType> _types = [
    HealthDataType.HEART_RATE,
    HealthDataType.BLOOD_OXYGEN,
    HealthDataType.STEPS,
    HealthDataType.BLOOD_PRESSURE_SYSTOLIC,
    HealthDataType.BLOOD_PRESSURE_DIASTOLIC,
    HealthDataType.BODY_TEMPERATURE,
  ];

  Future<bool> requestPermissions() async {
    try {
      if (await Permission.activityRecognition.isDenied) {
        await Permission.activityRecognition.request();
      }

      bool? hasPermissions = await _health.hasPermissions(_types);

      if (hasPermissions == null || !hasPermissions) {
        hasPermissions = await _health.requestAuthorization(_types);
      }

      return hasPermissions ?? false;
    } catch (e) {
      print('Error requesting health permissions: $e');
      return false;
    }
  }

  Future<HealthData?> getLatestHealthData() async {
    try {
      final now = DateTime.now();
      final yesterday = now.subtract(const Duration(days: 1));

      List<HealthDataPoint> healthData = await _health.getHealthDataFromTypes(
        startTime: yesterday,
        endTime: now,
        types: _types,
      );

      if (healthData.isEmpty) {
        return _getMockHealthData();
      }

      double? heartRate;
      double? oxygenLevel;
      int? steps;
      double? systolicBP;
      double? diastolicBP;
      double? temperature;

      for (var point in healthData) {
        final value = point.value;
        if (value is double || value is int) {
          switch (point.type) {
            case HealthDataType.HEART_RATE:
              heartRate = value.toDouble();
              break;
            case HealthDataType.BLOOD_OXYGEN:
              oxygenLevel = value.toDouble();
              break;
            case HealthDataType.STEPS:
              steps = value.toInt();
              break;
            case HealthDataType.BLOOD_PRESSURE_SYSTOLIC:
              systolicBP = value.toDouble();
              break;
            case HealthDataType.BLOOD_PRESSURE_DIASTOLIC:
              diastolicBP = value.toDouble();
              break;
            case HealthDataType.BODY_TEMPERATURE:
              temperature = value.toDouble();
              break;
            default:
              break;
          }
        }
      }

      return HealthData(
        timestamp: now,
        heartRate: heartRate,
        oxygenLevel: oxygenLevel,
        steps: steps,
        systolicBP: systolicBP,
        diastolicBP: diastolicBP,
        temperature: temperature,
      );
    } catch (e) {
      print('Error fetching health data: $e');
      return _getMockHealthData();
    }
  }

  HealthData _getMockHealthData() {
    return HealthData(
      timestamp: DateTime.now(),
      heartRate: 75.0,
      oxygenLevel: 98.0,
      steps: 5420,
      systolicBP: 120.0,
      diastolicBP: 80.0,
      temperature: 36.6,
    );
  }
}
