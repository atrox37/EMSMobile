// 应用根部件（MaterialApp.router）
//
// - 使用 Riverpod 管理主题/语言与认证状态；
// - 通过 auto_route 的 `routerConfig` 配置路由导航；
// - 根据当前主题动态设置状态栏样式（SystemUiOverlayStyle）。
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ems_mobile/l10n/app_localizations.dart';

import '../app/router/app_router.dart';
import '../features/auth/presentation/providers/auth_providers.dart';

/// 应用主入口 Widget
class App extends ConsumerStatefulWidget {
  const App({super.key});

  @override
  ConsumerState<App> createState() => _AppState();
}

/// App 状态：初始化路由与拼装应用配置
class _AppState extends ConsumerState<App> {
  late final AppRouter _router;

  @override
  void initState() {
    // 构建应用内的全局路由对象（含登录守卫）
    super.initState();
    _router = AppRouter(authGuard: AuthGuard());
  }

  @override
  Widget build(BuildContext context) {
    // 通过 Riverpod 读取登录态
    // - authNotifierProvider: 异步管理登录状态（本地读取/登录/登出）
    final auth = ref.watch(authNotifierProvider).valueOrNull;
    // 将当前 Token 写入内存单例，供路由守卫判定是否已登录
    AuthSession.instance.token = auth?.value;

    // 当前仅保留亮色主题，所以状态栏前景色固定为深色（黑字）
    final overlayStyle = SystemUiOverlayStyle.dark;

    // 基于 seed 自动生成一套 Material 3 配色，然后覆盖关键颜色
    const seed = Color(0xFF15335F);
    const accent = Color(0xFFFF6900);
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.light,
    ).copyWith(
      primary: seed,
      secondary: accent,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'EMS IoT',
        // ✅ 仅保留亮色主题（Material 3）
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: scheme,
          brightness: Brightness.light,
          // 缩小整体文本和组件大小（更“紧凑”的视觉密度）
          visualDensity: VisualDensity.compact,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          // ✅ 全局禁用点击时的灰色背景（splash/ripple 效果）
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          splashColor: Colors.transparent,
          textTheme: const TextTheme(
            displayLarge: TextStyle(fontSize: 32),
            displayMedium: TextStyle(fontSize: 28),
            displaySmall: TextStyle(fontSize: 24),
            headlineLarge: TextStyle(fontSize: 22),
            headlineMedium: TextStyle(fontSize: 20),
            headlineSmall: TextStyle(fontSize: 18),
            titleLarge: TextStyle(fontSize: 16),
            titleMedium: TextStyle(fontSize: 14),
            titleSmall: TextStyle(fontSize: 12),
            bodyLarge: TextStyle(fontSize: 14),
            bodyMedium: TextStyle(fontSize: 13),
            bodySmall: TextStyle(fontSize: 12),
            labelLarge: TextStyle(fontSize: 14),
            labelMedium: TextStyle(fontSize: 12),
            labelSmall: TextStyle(fontSize: 11),
          ),
          iconTheme: const IconThemeData(size: 20),
          inputDecorationTheme: const InputDecorationTheme(
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          ),
          listTileTheme: const ListTileThemeData(dense: true),
          appBarTheme: const AppBarTheme(toolbarHeight: 48),
          navigationBarTheme: const NavigationBarThemeData(height: 56),
        ),

        // 全局：缩小 textScaler（不做任何软键盘/输入框相关行为）
        builder: (context, child) {
          final data = MediaQuery.of(context);
          return MediaQuery(
            // 进一步整体缩小一点点（不会改变布局，只影响文字缩放）
            data: data.copyWith(textScaler: const TextScaler.linear(0.92)),
            child: child ?? const SizedBox.shrink(),
          );
        },

        /// ✅ 新版 auto_route 写法，用 `routerConfig`
        /// 将我们在 _router 中定义的路由表接入到应用
        routerConfig: _router.config(
          navigatorObservers: () => [AutoRouteObserver()],
        ),

        /// ❌ 这两行删掉（旧写法）
        /// routerDelegate: _router.delegate(
        ///   navigatorObservers: () => [AutoRouteObserver()],
        /// ),
        /// routeInformationParser: _router.defaultRouteParser(),

        // ✅ 仅保留 English（不跟随系统，不做语言切换）
        locale: const Locale('en'),
        supportedLocales: const [Locale('en')],
        localizationsDelegates: AppLocalizations.localizationsDelegates,
      ),
    );
  }
}
