// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Device _$DeviceFromJson(Map<String, dynamic> json) => Device(
  id: json['id'] as String,
  name: json['name'] as String,
  isOnline: json['isOnline'] as bool,
  signalStrength: (json['signalStrength'] as num).toInt(),
  lastSeen: json['lastSeen'] == null
      ? null
      : DateTime.parse(json['lastSeen'] as String),
);

Map<String, dynamic> _$DeviceToJson(Device instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'isOnline': instance.isOnline,
  'signalStrength': instance.signalStrength,
  'lastSeen': instance.lastSeen?.toIso8601String(),
};
