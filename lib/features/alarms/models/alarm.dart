import 'package:json_annotation/json_annotation.dart';

part 'alarm.g.dart';

/// 告警模型（合并 Entity + Model）
///
/// 包含 JSON 序列化和业务逻辑，直接用于业务层。
@JsonSerializable()
class Alarm {
  const Alarm({
    required this.id,
    required this.type,
    required this.level, // 严重/警告/正常
    required this.stationId,
    this.stationName,
    required this.deviceId,
    this.deviceName,
    required this.message,
    required this.timestamp,
    this.status, // 已处理/未处理
  });

  /// 告警唯一标识
  final String id;
  /// 告警类型（如：Single Cell Overvoltage、Charge Overtemperature）
  final String type;
  /// 告警等级：critical/severe（严重/红色）、warning（警告/橙色）、info/normal（正常/绿色）
  final String level;
  /// 关联的电站ID
  final String stationId;
  /// 关联的电站名称
  final String? stationName;
  /// 关联的设备ID
  final String deviceId;
  /// 关联的设备名称
  final String? deviceName;
  /// 告警消息
  final String message;
  /// 告警时间戳
  final DateTime timestamp;
  /// 告警状态：resolved（已处理）、unresolved（未处理）
  final String? status;

  /// 从 JSON 构造告警模型
  factory Alarm.fromJson(Map<String, dynamic> json) => _$AlarmFromJson(json);

  /// 转为 JSON
  Map<String, dynamic> toJson() => _$AlarmToJson(this);

  // 业务方法可以直接在这里
  /// 是否为严重告警
  bool get isCritical => level == 'critical' || level == 'severe';

  /// 是否为警告级别
  bool get isWarning => level == 'warning';

  /// 是否为信息级别
  bool get isInfo => level == 'info' || level == 'normal';

  /// 是否已处理
  bool get isResolved => status == 'resolved';

  /// 告警等级颜色（用于 UI）
  String get levelColor {
    if (isCritical) return 'red';
    if (isWarning) return 'orange';
    return 'green';
  }
}

