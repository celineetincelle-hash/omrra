import 'package:cloud_firestore/cloud_firestore.dart';

class AlertModel {
  final String id;
  final String deviceId;
  final String userId;
  final String groupId;
  final String type; // Ex: 'SOS', 'FallDetected', 'GeofenceEnter', 'GeofenceExit'
  final String message;
  final double? latitude;
  final double? longitude;
  final DateTime timestamp;
  bool isResolved;

  AlertModel({
    required this.id,
    required this.deviceId,
    required this.userId,
    required this.groupId,
    required this.type,
    required this.message,
    this.latitude,
    this.longitude,
    required this.timestamp,
    this.isResolved = false,
  });

  factory AlertModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return AlertModel(
      id: doc.id,
      deviceId: data['deviceId'] ?? '',
      userId: data['userId'] ?? '',
      groupId: data['groupId'] ?? '',
      type: data['type'] ?? '',
      message: data['message'] ?? '',
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      isResolved: data['isResolved'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'deviceId': deviceId,
      'userId': userId,
      'groupId': groupId,
      'type': type,
      'message': message,
      'latitude': latitude,
      'longitude': longitude,
      'timestamp': Timestamp.fromDate(timestamp),
      'isResolved': isResolved,
    };
  }

  AlertModel copyWith({
    String? id,
    String? deviceId,
    String? userId,
    String? groupId,
    String? type,
    String? message,
    double? latitude,
    double? longitude,
    DateTime? timestamp,
    bool? isResolved,
  }) {
    return AlertModel(
      id: id ?? this.id,
      deviceId: deviceId ?? this.deviceId,
      userId: userId ?? this.userId,
      groupId: groupId ?? this.groupId,
      type: type ?? this.type,
      message: message ?? this.message,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      timestamp: timestamp ?? this.timestamp,
      isResolved: isResolved ?? this.isResolved,
    );
  }
}


