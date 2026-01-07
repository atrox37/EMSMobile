// 全局 SnackBar 工具
import 'package:flutter/material.dart';

class AppSnackBar {
  /// 便捷显示一条浮动样式的 SnackBar
  static void show(
    BuildContext context, {
    required String message,
    Color? backgroundColor,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor ?? Theme.of(context).colorScheme.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

