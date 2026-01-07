// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_stats.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HomeStats _$HomeStatsFromJson(Map<String, dynamic> json) => HomeStats(
  todaySavings: (json['todaySavings'] as num).toDouble(),
  totalSavings: (json['totalSavings'] as num).toDouble(),
  stationStatus: StationStatus.fromJson(
    json['stationStatus'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$HomeStatsToJson(HomeStats instance) => <String, dynamic>{
  'todaySavings': instance.todaySavings,
  'totalSavings': instance.totalSavings,
  'stationStatus': instance.stationStatus,
};

StationStatus _$StationStatusFromJson(Map<String, dynamic> json) =>
    StationStatus(
      normal: (json['normal'] as num).toInt(),
      offline: (json['offline'] as num).toInt(),
      fault: (json['fault'] as num).toInt(),
      alarm: (json['alarm'] as num).toInt(),
    );

Map<String, dynamic> _$StationStatusToJson(StationStatus instance) =>
    <String, dynamic>{
      'normal': instance.normal,
      'offline': instance.offline,
      'fault': instance.fault,
      'alarm': instance.alarm,
    };
