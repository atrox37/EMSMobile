import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
import 'package:ems_mobile/l10n/app_localizations.dart';

/// 用户详情页面
@RoutePage()
class UserDetailPage extends StatelessWidget {
  const UserDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    // 模拟用户数据（实际项目中应从认证状态获取）
    const userName = 'John Doe';
    const organization = 'Solar Energy Group';
    const role = 'Administrator';
    const email = 'john.doe@example.com';
    const phone = '+1 234-567-8900';
    const department = 'Operations';
    const joinDate = '2023-01-15';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.userInfo),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Personal Information',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _DetailRow(
                    icon: Icons.person,
                    label: 'Name',
                    value: userName,
                  ),
                  const Divider(height: 24),
                  _DetailRow(
                    icon: Icons.email,
                    label: 'Email',
                    value: email,
                  ),
                  const Divider(height: 24),
                  _DetailRow(
                    icon: Icons.phone,
                    label: 'Phone',
                    value: phone,
                  ),
                  const Divider(height: 24),
                  _DetailRow(
                    icon: Icons.business,
                    label: 'Department',
                    value: department,
                  ),
                  const Divider(height: 24),
                  _DetailRow(
                    icon: Icons.calendar_today,
                    label: 'Join Date',
                    value: joinDate,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Organization',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _DetailRow(
                    icon: Icons.apartment,
                    label: 'Organization',
                    value: organization,
                  ),
                  const Divider(height: 24),
                  _DetailRow(
                    icon: Icons.security,
                    label: 'Role',
                    value: role,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

