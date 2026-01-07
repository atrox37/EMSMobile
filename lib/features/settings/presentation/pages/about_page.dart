import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
import 'package:ems_mobile/l10n/app_localizations.dart';

/// 关于页面
@RoutePage()
class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  String _version = '1.0.0';
  String _appName = 'Monarch';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.about),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 40),
          // 软件图标
          Center(
            child: Image.asset(
              'assets/images/logo-monarch.png',
              height: 80,
              width: 200,
              fit: BoxFit.fitWidth,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.solar_power,
                  size: 40,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          // 应用名称
          Center(
            child: Text(
              _appName,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 40),
          // 版本
          _AboutItem(
            icon: Icons.info_outline,
            label: 'Version',
            value: _version,
            onTap: null,
          ),
          const Divider(height: 1),
          // 关于我们
          _AboutItem(
            icon: Icons.description_outlined,
            label: 'About Us',
            value: 'Learn more about our company',
            onTap: () {
              // TODO: 跳转到关于我们页面
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('About Us page coming soon')),
              );
            },
          ),
          const Divider(height: 1),
          // 联系我们
          _AboutItem(
            icon: Icons.contact_mail_outlined,
            label: 'Contact Us',
            value: 'support@example.com',
            onTap: () {
              // TODO: 实现邮件发送功能
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Contact: support@example.com')),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _AboutItem extends StatelessWidget {
  const _AboutItem({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final item = ListTile(
      leading: Icon(icon, color: theme.colorScheme.primary),
      title: Text(label),
      subtitle: Text(value),
      trailing: onTap != null
          ? Icon(
              Icons.chevron_right,
              color: theme.colorScheme.onSurfaceVariant,
            )
          : null,
      onTap: onTap,
    );

    if (onTap == null) {
      return item;
    }

    return InkWell(
      onTap: onTap,
      child: item,
    );
  }
}

