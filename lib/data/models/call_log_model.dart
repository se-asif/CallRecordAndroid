import 'package:hive/hive.dart';

part 'call_log_model.g.dart';

@HiveType(typeId: 0)
class CallLogModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final int userId;

  @HiveField(2)
  final String phoneNumber;

  @HiveField(3)
  final String type; // RINGING, OFFHOOK, MISSED, etc.

  @HiveField(4)
  final int duration;

  @HiveField(5)
  final int timestamp;

  @HiveField(6)
  final String? recordingPath;

  @HiveField(7)
  final int syncStatus; // 0 = pending, 1 = synced

  @HiveField(8)
  final String? contactName;

  @HiveField(9)
  final String? callId; // For grouping multiple states

  @HiveField(10)
  final double? latitude;

  @HiveField(11)
  final double? longitude;

  CallLogModel({
    required this.id,
    required this.userId,
    required this.phoneNumber,
    required this.type,
    required this.duration,
    required this.timestamp,
    this.recordingPath,
    required this.syncStatus,
    this.contactName,
    this.callId,
    this.latitude,
    this.longitude,
  });

  factory CallLogModel.fromMap(Map<String, dynamic> map, int userId) {
    final timestamp = map['timestamp'] ?? DateTime.now().millisecondsSinceEpoch;
    return CallLogModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      phoneNumber: map['number'] ?? 'Unknown',
      type: map['state'] ?? 'UNKNOWN',
      duration: 0,
      timestamp: timestamp,
      syncStatus: 0,
      contactName: map['contactName'],
      callId: map['callId'] ?? timestamp.toString(),
      latitude: map['latitude'],
      longitude: map['longitude'],
    );
  }

  CallLogModel copyWith({
    String? id,
    int? userId,
    String? phoneNumber,
    String? type,
    int? duration,
    int? timestamp,
    String? recordingPath,
    int? syncStatus,
    String? contactName,
    String? callId,
    double? latitude,
    double? longitude,
  }) {
    return CallLogModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      type: type ?? this.type,
      duration: duration ?? this.duration,
      timestamp: timestamp ?? this.timestamp,
      recordingPath: recordingPath ?? this.recordingPath,
      syncStatus: syncStatus ?? this.syncStatus,
      contactName: contactName ?? this.contactName,
      callId: callId ?? this.callId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}
