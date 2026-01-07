import 'package:json_annotation/json_annotation.dart';

part 'device.g.dart';

/// 设备模型（合并 Entity + Model）
///
/// 包含 JSON 序列化和业务逻辑，直接用于业务层。
@JsonSerializable()
class Device {
  const Device({
    required this.id,
    required this.name,
    required this.isOnline,
    required this.signalStrength,
    this.lastSeen,
  });

  /// 设备唯一标识
  final String id;
  /// 设备名称
  final String name;
  /// 是否在线
  final bool isOnline;
  /// 信号强度（0-100）
  final int signalStrength;
  /// 最近在线时间（可空）
  final DateTime? lastSeen;

  /// 从 JSON 构造设备模型
  factory Device.fromJson(Map<String, dynamic> json) => _$DeviceFromJson(json);

  /// 转为 JSON
  Map<String, dynamic> toJson() => _$DeviceToJson(this);

  // 业务方法可以直接在这里
  /// 设备是否健康（信号强度 > 50）
  bool get isHealthy => signalStrength > 50;

  /// 状态文本
  String get statusText => isOnline ? '在线' : '离线';
}

