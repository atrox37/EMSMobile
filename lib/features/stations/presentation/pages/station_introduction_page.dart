import 'package:flutter/material.dart';
import 'package:ems_mobile/features/stations/models/station.dart';

// 电站简介页
//
// 展示电站的基本信息、业主信息、其他信息
class StationIntroductionPage extends StatelessWidget {
  const StationIntroductionPage({super.key, required this.station});

  final Station station;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 电站信息卡片：Location、Installation Date、Assigned Technician、System Capacity（每个卡片单独占据一行）
          _InfoCard(
            icon: Icons.location_on,
            label: 'Location',
            value: station.location ?? 'Unknown',
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 5),
          _InfoCard(
            icon: Icons.calendar_today,
            label: 'Installation Date',
            value: '2024-01-15',
            color: theme.colorScheme.secondary,
          ),
          const SizedBox(height: 5),
          _InfoCard(
            icon: Icons.person,
            label: 'Assigned Technician',
            value: 'John Smith',
            color: theme.colorScheme.tertiary,
          ),
          const SizedBox(height: 5),
          _InfoCard(
            icon: Icons.battery_charging_full,
            label: 'System Capacity',
            value: '${station.installedCapacity ?? 0} kW',
            color: Colors.green,
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题（最左边）
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const Spacer(),
            // 内容（最右边，支持换行）
            Expanded(
              flex: 2,
              child: Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
