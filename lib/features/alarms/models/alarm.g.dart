// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alarm.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Alarm _$AlarmFromJson(Map<String, dynamic> json) => Alarm(
  id: json['id'] as String,
  type: json['type'] as String,
  level: json['level'] as String,
  stationId: json['stationId'] as String,
  stationName: json['stationName'] as String?,
  deviceId: json['deviceId'] as String,
  deviceName: json['deviceName'] as String?,
  message: json['message'] as String,
  timestamp: DateTime.parse(json['timestamp'] as String),
  status: json['status'] as String?,
);

Map<String, dynamic> _$AlarmToJson(Alarm instance) => <String, dynamic>{
  'id': instance.id,
  'type': instance.type,
  'level': instance.level,
  'stationId': instance.stationId,
  'stationName': instance.stationName,
  'deviceId': instance.deviceId,
  'deviceName': instance.deviceName,
  'message': instance.message,
  'timestamp': instance.timestamp.toIso8601String(),
  'status': instance.status,
};
