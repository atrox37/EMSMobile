// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'station.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Station _$StationFromJson(Map<String, dynamic> json) => Station(
  id: json['id'] as String,
  name: json['name'] as String,
  type: json['type'] as String,
  status: json['status'] as String,
  pvPower: (json['pvPower'] as num?)?.toDouble(),
  storagePower: (json['storagePower'] as num?)?.toDouble(),
  todayCharge: (json['todayCharge'] as num?)?.toDouble(),
  todayDischarge: (json['todayDischarge'] as num?)?.toDouble(),
  installedCapacity: (json['installedCapacity'] as num?)?.toDouble(),
  realTimePower: (json['realTimePower'] as num?)?.toDouble(),
  todayGeneration: (json['todayGeneration'] as num?)?.toDouble(),
  location: json['location'] as String?,
  lastUpdate: json['lastUpdate'] == null
      ? null
      : DateTime.parse(json['lastUpdate'] as String),
);

Map<String, dynamic> _$StationToJson(Station instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'type': instance.type,
  'status': instance.status,
  'pvPower': instance.pvPower,
  'storagePower': instance.storagePower,
  'todayCharge': instance.todayCharge,
  'todayDischarge': instance.todayDischarge,
  'installedCapacity': instance.installedCapacity,
  'realTimePower': instance.realTimePower,
  'todayGeneration': instance.todayGeneration,
  'location': instance.location,
  'lastUpdate': instance.lastUpdate?.toIso8601String(),
};
