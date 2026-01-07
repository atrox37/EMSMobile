import 'package:flutter/material.dart';

/// 设备卡片组件
///
/// 展示设备的在线状态、名称与信号强度，点击可触发 `onTap`。
class DeviceCard extends StatelessWidget {
  const DeviceCard({
    super.key,
    required this.name,
    required this.isOnline,
    required this.signalStrength,
    this.onTap,
    required this.onlineLabel,
    required this.offlineLabel,
    required this.signalLabel,
  });

  /// 设备名称
  final String name;
  /// 在线状态
  final bool isOnline;
  /// 信号强度（0-100）
  final int signalStrength;
  /// 点击回调
  final VoidCallback? onTap;
  /// 本地化：在线文案
  final String onlineLabel;
  /// 本地化：离线文案
  final String offlineLabel;
  /// 本地化：信号文案
  final String signalLabel;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(
          isOnline ? Icons.cloud_done : Icons.cloud_off,
          color: isOnline ? Colors.green : Colors.grey,
        ),
        title: Text(name),
        subtitle: Text(
          '${isOnline ? onlineLabel : offlineLabel} · $signalLabel: $signalStrength%',
        ),
        onTap: onTap,
      ),
    );
  }
}
