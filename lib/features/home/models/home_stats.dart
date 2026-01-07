import 'package:json_annotation/json_annotation.dart';

part 'home_stats.g.dart';

/// 首页统计数据模型（合并 Entity + Model）
///
/// 包含 JSON 序列化和业务逻辑，直接用于业务层。
@JsonSerializable()
class HomeStats {
  const HomeStats({
    required this.todaySavings, // 今日节省费用（元）
    required this.totalSavings, // 累计节省费用（元）
    required this.stationStatus, // 电站状态统计
  });

  /// 今日节省费用（元）
  final double todaySavings;
  /// 累计节省费用（元）
  final double totalSavings;
  /// 电站状态统计
  final StationStatus stationStatus;

  /// 从 JSON 构造首页统计数据模型
  factory HomeStats.fromJson(Map<String, dynamic> json) => _$HomeStatsFromJson(json);

  /// 转为 JSON
  Map<String, dynamic> toJson() => _$HomeStatsToJson(this);
}

/// 电站状态统计
@JsonSerializable()
class StationStatus {
  const StationStatus({
    required this.normal, // 正常数量
    required this.offline, // 离线数量
    required this.fault, // 故障数量
    required this.alarm, // 告警数量
  });

  /// 正常电站数量
  final int normal;
  /// 离线电站数量
  final int offline;
  /// 故障电站数量
  final int fault;
  /// 告警电站数量
  final int alarm;

  /// 从 JSON 构造电站状态统计模型
  factory StationStatus.fromJson(Map<String, dynamic> json) => _$StationStatusFromJson(json);

  /// 转为 JSON
  Map<String, dynamic> toJson() => _$StationStatusToJson(this);

  /// 总数量
  int get total => normal + offline + fault + alarm;
}

