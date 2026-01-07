import 'package:json_annotation/json_annotation.dart';

part 'station.g.dart';

/// 电站模型（合并 Entity + Model）
///
/// 包含 JSON 序列化和业务逻辑，直接用于业务层。
@JsonSerializable()
class Station {
  const Station({
    required this.id,
    required this.name,
    required this.type,
    required this.status, // 正常/离线/故障/告警
    this.pvPower, // 光伏功率 (kW)
    this.storagePower, // 储能功率 (kW)
    this.todayCharge, // 今日充电量 (kWh)
    this.todayDischarge, // 今日放电量 (kWh)
    this.installedCapacity, // 装机容量 (kWp)
    this.realTimePower, // 实时功率 (kW)
    this.todayGeneration, // 今日发电量 (kWh)
    this.location,
    this.lastUpdate,
  });

  /// 电站唯一标识
  final String id;
  /// 电站名称
  final String name;
  /// 电站类型（如：工商业储能、户用光伏、分布式光伏）
  final String type;
  /// 电站状态：normal（正常）、offline（离线）、fault（故障）、alarm（告警）
  final String status;
  /// 光伏功率 (kW)
  final double? pvPower;
  /// 储能功率 (kW)
  final double? storagePower;
  /// 今日充电量 (kWh)
  final double? todayCharge;
  /// 今日放电量 (kWh)
  final double? todayDischarge;
  /// 装机容量 (kWp)
  final double? installedCapacity;
  /// 实时功率 (kW)
  final double? realTimePower;
  /// 今日发电量 (kWh)
  final double? todayGeneration;
  /// 电站位置
  final String? location;
  /// 最后更新时间
  final DateTime? lastUpdate;

  /// 从 JSON 构造电站模型
  factory Station.fromJson(Map<String, dynamic> json) => _$StationFromJson(json);

  /// 转为 JSON
  Map<String, dynamic> toJson() => _$StationToJson(this);

  // 业务方法可以直接在这里
  /// 是否正常
  bool get isNormal => status == 'normal';

  /// 是否离线
  bool get isOffline => status == 'offline';

  /// 是否有故障
  bool get hasFault => status == 'fault';

  /// 是否有告警
  bool get hasAlarm => status == 'alarm';

  /// 状态颜色（用于 UI）
  String get statusColor {
    switch (status) {
      case 'normal':
        return 'green';
      case 'offline':
        return 'grey';
      case 'fault':
        return 'red';
      case 'alarm':
        return 'orange';
      default:
        return 'grey';
    }
  }
}

