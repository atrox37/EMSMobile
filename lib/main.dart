// 应用入口（main）
//
// - ProviderScope：Riverpod 的全局作用域，所有 Provider 都挂在其下；
// - App：见 lib/app/app.dart，包含 MaterialApp.router 与主题/语言/路由配置。
import 'package:ems_mobile/app/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
void main() {
  // 确保与平台的绑定已初始化（如需要在 runApp 前调用平台 API）
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: App()));

}
