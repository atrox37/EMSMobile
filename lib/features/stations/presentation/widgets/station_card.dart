import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:auto_route/auto_route.dart';
import 'package:ems_mobile/features/stations/models/station.dart';
import 'package:ems_mobile/features/alarms/presentation/providers/alarm_providers.dart';
import 'package:ems_mobile/app/router/app_router.dart';
import 'package:flutter_animate/flutter_animate.dart';

// 电站卡片组件
//
// 展示单个电站的信息，包括：
// - 电站名称和状态
// - 光伏功率、储能功率
// - 今日充电量、今日放电量
class StationCard extends ConsumerWidget {
  const StationCard({
    super.key,
    required this.station,
    required this.onTap,
  });

  final Station station;
  final VoidCallback onTap;

  Color _getStatusColor(String status) {
    switch (status) {
      case 'normal':
        return Colors.green;
      case 'offline':
        return Colors.grey;
      case 'fault':
        return Colors.red;
      case 'alarm':
        return const Color(0xFFFF6900);
      default:
        return Colors.grey;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'normal':
        return 'Running';
      case 'offline':
        return 'Offline';
      case 'fault':
        return 'Fault';
      case 'alarm':
        return 'Alarm';
      default:
        return status;
    }
  }

  IconData _getStatusIcon(String status) {
    return switch (status) {
      'normal' => Icons.play_circle_fill,
      'alarm' => Icons.warning_amber_rounded,
      'fault' => Icons.error_outline,
      'offline' => Icons.cloud_off,
      _ => Icons.info_outline,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final statusColor = _getStatusColor(station.status);
    
    // 获取该站点的告警数量
    final alarms = ref.watch(
      alarmListNotifierProvider(stationId: station.id, level: null, deviceId: null, keyword: null),
    );
    final alarmCount = alarms.valueOrNull?.length ?? 0;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 电站名称和状态（状态在右侧）
              Row(
                children: [
                  Expanded(
                    child: Text(
                      station.name,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  // 状态模块（放在名称右侧，可点击跳转）
                  InkWell(
                    onTap: () {
                      if (station.status == 'alarm') {
                        // 告警状态：跳转到告警页面，并自动筛选该站点
                        context.pushRoute(
                          AlarmListRoute(initialStationId: station.id),
                        );
                      } else {
                        // 其他状态：跳转到station页面，并筛选对应状态
                        final tabIndex = switch (station.status) {
                          'normal' => 1, // Running
                          'fault' => 3,  // Fault
                          'offline' => 4, // Offline
                          _ => 0, // All
                        };
                        context.pushRoute(
                          StationListRoute(initialTabIndex: tabIndex),
                        );
                      }
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Badge(
                      label: station.status == 'alarm' && alarmCount > 0
                          ? Text(
                              '$alarmCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 9,
                              ),
                            )
                          : null,
                      backgroundColor: station.status == 'alarm' && alarmCount > 0
                          ? statusColor
                          : Colors.transparent,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: statusColor),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _getStatusIcon(station.status),
                              size: 12,
                              color: statusColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _getStatusLabel(station.status),
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // 数据网格
              Row(
                children: [
                  Expanded(
                    child: _DataItem(
                      label: 'PV Power',
                      value: '${station.pvPower ?? 0}',
                      unit: 'kW',
                      icon: Icons.solar_power,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _DataItem(
                      label: 'ESS Power',
                      value: '${station.storagePower ?? 0}',
                      unit: 'kW',
                      icon: Icons.battery_charging_full,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              Row(
                children: [
                  Expanded(
                    child: _DataItem(
                      label: 'Today Charge',
                      value: '${station.todayCharge ?? 0}',
                      unit: 'kWh',
                      icon: Icons.arrow_downward,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _DataItem(
                      label: 'Today Discharge',
                      value: '${station.todayDischarge ?? 0}',
                      unit: 'kWh',
                      icon: Icons.arrow_upward,
                      color: const Color(0xFFFF6900),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 300.ms)
        .slideY(begin: 0.1, end: 0);
  }
}

// 数据项组件
class _DataItem extends StatelessWidget {
  const _DataItem({
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    this.color,
  });

  final String label;
  final String value;
  final String unit;
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final itemColor = color ?? theme.colorScheme.primary;
    
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: itemColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: itemColor),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: itemColor,
                ),
              ),
              const SizedBox(width: 2),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  unit,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: itemColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

