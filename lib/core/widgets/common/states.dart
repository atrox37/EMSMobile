// 通用状态视图集合：加载/错误/空
import 'package:flutter/material.dart';

/// 加载中视图
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message});
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          if (message != null) ...[
            const SizedBox(height: 12),
            Text(message!),
          ]
        ],
      ),
    );
  }
}

/// 错误视图（可选“重试”按钮）
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, this.message, this.onRetry});
  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message ?? 'Error'),
          if (onRetry != null) ...[
            const SizedBox(height: 8),
            ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
          ]
        ],
      ),
    );
  }
}

/// 空数据视图
class EmptyView extends StatelessWidget {
  const EmptyView({super.key, this.message});
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(child: Text(message ?? 'Empty'));
  }
}

