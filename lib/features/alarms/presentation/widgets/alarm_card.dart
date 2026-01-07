import 'package:flutter/material.dart';
import 'package:ems_mobile/features/alarms/models/alarm.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';

// 告警卡片组件
//
// 展示单个告警的信息，根据等级显示不同颜色：
// - 严重：#4d4b72
// - 警告：#4e526e
// - 正常：#385689
class AlarmCard extends StatelessWidget {
  const AlarmCard({super.key, required this.alarm});

  final Alarm alarm;

  Color _getLevelColor(String level) {
    switch (level) {
      case 'critical':
      case 'severe': // 兼容旧数据
        return const Color(0xFFda3333); // Critical Alarm
      case 'warning':
        return const Color(0xFFFF6900); // Warning Alarm
      case 'info':
      case 'normal': // 兼容旧数据
        return const Color(0xFF1d86ff); // Info Alarm
      default:
        return Colors.grey;
    }
  }

  IconData _getLevelIcon(String level) {
    switch (level) {
      case 'critical':
      case 'severe': // 兼容旧数据
        return Icons.error;
      case 'warning':
        return Icons.warning;
      case 'info':
      case 'normal': // 兼容旧数据
        return Icons.info;
      default:
        return Icons.help;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final levelColor = _getLevelColor(alarm.level);
    final dateTimeFormat = DateFormat('yyyy-MM-dd HH:mm:ss');

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: levelColor.withValues(alpha: 0.4),
          width: 1.5,
        ),
      ),
      color: levelColor.withValues(alpha: 0.2), // 更明显的背景色
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 第一层：告警等级小图标 + 告警信息
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: levelColor.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    _getLevelIcon(alarm.level),
                    size: 18,
                    color: levelColor,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    alarm.type,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: levelColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // 第二层：告警的电站（图标+名字）
            Row(
              children: [
                Icon(
                  Icons.power,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    alarm.stationName ?? alarm.stationId,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            // 第三层：告警的设备（图标+名字）
            Row(
              children: [
                Icon(
                  Icons.devices,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    alarm.deviceName ?? alarm.deviceId,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // 第四层：告警时间（从右侧开始排布）
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                dateTimeFormat.format(alarm.timestamp),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 300.ms)
        .slideX(begin: 0.1, end: 0);
  }
}


