// 应用路由与页面定义（auto_route v9）
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ems_mobile/l10n/app_localizations.dart';
import 'package:ems_mobile/core/widgets/common/states.dart';
import 'package:ems_mobile/core/widgets/common/app_snack_bar.dart';
import 'package:ems_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:ems_mobile/features/devices/presentation/providers/device_providers.dart';
import 'package:ems_mobile/features/devices/presentation/widgets/device_card.dart';
import 'package:ems_mobile/features/auth/presentation/pages/privacy_policy_page.dart';
import 'package:ems_mobile/features/auth/presentation/pages/terms_page.dart';
import 'package:ems_mobile/features/home/presentation/pages/home_page.dart';
import 'package:ems_mobile/features/stations/presentation/pages/station_list_page.dart';
import 'package:ems_mobile/features/stations/presentation/pages/station_detail_page.dart';
import 'package:ems_mobile/features/stations/presentation/pages/station_search_page.dart';
import 'package:ems_mobile/features/alarms/presentation/pages/alarm_list_page.dart';
import 'package:ems_mobile/features/alarms/presentation/pages/alarm_search_page.dart';
import 'package:ems_mobile/features/alarms/presentation/providers/alarm_providers.dart';
import 'package:ems_mobile/features/settings/presentation/widgets/avatar_widget.dart';
import 'package:ems_mobile/features/settings/presentation/pages/user_detail_page.dart';
import 'package:ems_mobile/features/settings/presentation/pages/usage_statement_page.dart';
import 'package:ems_mobile/features/settings/presentation/pages/app_share_page.dart';
import 'package:ems_mobile/features/settings/presentation/pages/about_page.dart';
import 'package:ems_mobile/features/settings/presentation/pages/change_password_page.dart';
import 'package:ems_mobile/features/auth/data/datasources/local/auth_local_data_source.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_animate/flutter_animate.dart';

part 'app_router.gr.dart';

/// 简单的登录状态单例
/// 简单的登录状态单例，持有内存中的 Token。
class AuthSession {
  AuthSession._();
  static final AuthSession instance = AuthSession._();
  String? token;
  bool get isLoggedIn => token != null && token!.isNotEmpty;
}

/// 路由守卫：未登录跳登录页
/// 路由守卫：未登录则强制跳转至登录页。
class AuthGuard extends AutoRouteGuard {
  AuthGuard();

  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) async {
    // 若已登录，放行；否则清空并替换到登录页
    if (AuthSession.instance.isLoggedIn) {
      resolver.next(true);
    } else {
      router.replaceAll([const LoginRoute()]);
    }
  }
}

/// 路由配置（auto_route 9.x）
/// 路由配置（使用 replaceInRouteName 简化类型名后缀）
@AutoRouterConfig(replaceInRouteName: 'Page,Route')
class AppRouter extends RootStackRouter {
  AppRouter({required this.authGuard});

  final AuthGuard authGuard;

  // 先不重写 defaultRouteType，避免版本差异带来额外问题
  // @override
  // RouteType get defaultRouteType => const RouteType.adaptive();

  @override
  List<AutoRoute> get routes => [
    // 独立的登录页路由
    AutoRoute(page: LoginRoute.page, path: '/login'),
    // 文档页面（无需登录）
    AutoRoute(page: PrivacyPolicyRoute.page, path: '/privacy-policy'),
    AutoRoute(page: TermsRoute.page, path: '/terms'),
    // 主页（带底部 Tab），要求登录后可访问
    AutoRoute(
      page: HomeRoute.page,
      initial: true,
      guards: [authGuard],
      children: [
        // 底部 Tab：首页
        AutoRoute(page: HomeTabRoute.page, path: 'home', initial: true),
        // 底部 Tab：电站列表
        AutoRoute(page: StationListRoute.page, path: 'stations'),
        // 底部 Tab：告警列表
        AutoRoute(page: AlarmListRoute.page, path: 'alarms'),
        // 底部 Tab：设置页
        AutoRoute(page: SettingsRoute.page, path: 'settings'),
      ],
    ),
    // 电站详情页（受守卫保护）
    AutoRoute(
      page: StationDetailRoute.page,
      path: '/station/:id',
      guards: [authGuard],
    ),
    // 电站搜索页（受守卫保护）
    AutoRoute(
      page: StationSearchRoute.page,
      path: '/station-search',
      guards: [authGuard],
    ),
    // 告警搜索页（受守卫保护）
    AutoRoute(
      page: AlarmSearchRoute.page,
      path: '/alarm-search',
      guards: [authGuard],
    ),
    // 设置相关页面（受守卫保护）
    AutoRoute(
      page: UserDetailRoute.page,
      path: '/user-detail',
      guards: [authGuard],
    ),
    AutoRoute(
      page: UsageStatementRoute.page,
      path: '/usage-statement',
      guards: [authGuard],
    ),
    AutoRoute(
      page: AppShareRoute.page,
      path: '/app-share',
      guards: [authGuard],
    ),
    AutoRoute(
      page: AboutRoute.page,
      path: '/about',
      guards: [authGuard],
    ),
    AutoRoute(
      page: ChangePasswordRoute.page,
      path: '/change-password',
      guards: [authGuard],
    ),
    // 设备详情页（受守卫保护，保留兼容）
    AutoRoute(
      page: DeviceDetailRoute.page,
      path: '/device/:id',
      guards: [authGuard],
    ),
  ];
}

// ================== 以下是各个页面 ==================

@RoutePage()
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _captcha = TextEditingController();

  bool _agreeToTerms = false;
  bool _rememberPassword = false;
  String _captchaCode = 'ABCD'; // 模拟验证码

  @override
  void initState() {
    super.initState();
    // 加载保存的账号密码（如果有）
    _loadSavedCredentials();
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _captcha.dispose();
    super.dispose();
  }

  /// 邮箱格式校验（简单规则：xxx@yyy.zzz）
  bool _isValidEmail(String input) {
    final value = input.trim();
    if (value.isEmpty) return false;
    // 这不是 RFC 完整实现，但足够用于基础前端校验
    final reg = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    return reg.hasMatch(value);
  }

  // 加载保存的账号密码
  void _loadSavedCredentials() async {
    try {
      final localDataSource = AuthLocalDataSource();
      await localDataSource.init();
      final saved = localDataSource.getSavedCredentials();
      final rememberPassword = localDataSource.getRememberPassword();

      if (mounted && rememberPassword && saved['email'] != null) {
        setState(() {
          _email.text = saved['email'] ?? '';
          _password.text = saved['password'] ?? '';
          _rememberPassword = rememberPassword;
        });
      }
    } catch (e) {
      // 忽略加载错误
    }
  }

  // 保存账号密码
  void _saveCredentials() async {
    try {
      final localDataSource = AuthLocalDataSource();
      await localDataSource.init();
      await localDataSource.saveCredentials(
        _email.text,
        _password.text,
        _rememberPassword,
      );
    } catch (e) {
      // 忽略保存错误
    }
  }

  // 刷新验证码（模拟）
  void _refreshCaptcha() {
    setState(() {
      _captchaCode = '${DateTime.now().millisecondsSinceEpoch % 10000}'.padLeft(
        4,
        '0',
      );
      _captcha.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final auth = ref.watch(authNotifierProvider);
    final isLoading = auth.isLoading;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            // 登录页背景：Solar V Outline（淡淡一层，不影响可读性）
            Positioned.fill(
              child: IgnorePointer(
                // 背景图稍微缩小一些：居中缩放，而不是 cover 铺满
                child: Center(
                  child: FractionallySizedBox(
                    widthFactor: 2,
                    heightFactor: 2,
                    child: Image.asset(
                      'assets/images/logo-Solar V_Outline.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                      const SizedBox(height: 30),

                      // 登录页 Logo（替换原来的 MOSS Solar 文案）
                      Image.asset(
                            'assets/images/logo-monarch.png',
                            height: 44,
                            width: 200,
                            fit: BoxFit.fitWidth,
                            errorBuilder: (context, error, stackTrace) => Text(
                              'Monarch',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          )
                          .animate()
                          .fadeIn(duration: 300.ms)
                          .slideY(begin: -0.1, end: 0),

                      const SizedBox(height: 32),

                      // 邮箱输入框（带淡入动画）
                      TextField(
                            controller: _email,
                            style: theme.textTheme.bodyMedium,
                            decoration: InputDecoration(
                              labelText: l10n.email,
                              labelStyle: theme.textTheme.bodyMedium,
                              prefixIcon: const Icon(
                                Icons.email_outlined,
                                size: 20,
                              ),
                              // ✅ 白色背景：盖住登录页背景图，输入更清晰
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              // 禁止输入空格（更像真实邮箱输入）
                              helperText: ' ',
                            ),
                          )
                          .animate()
                          .fadeIn(duration: 300.ms)
                          .slideY(begin: -0.1, end: 0),

                      // 密码输入框（带淡入动画）
                      TextField(
                            controller: _password,
                            obscureText: true,
                            style: theme.textTheme.bodyMedium,
                            decoration: InputDecoration(
                              labelText: l10n.password,
                              labelStyle: theme.textTheme.bodyMedium,
                              prefixIcon: const Icon(
                                Icons.lock_outlined,
                                size: 20,
                              ),
                              // ✅ 白色背景：盖住登录页背景图
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              helperText: ' ',
                            ),
                          )
                          .animate()
                          .fadeIn(duration: 300.ms, delay: 100.ms)
                          .slideY(begin: -0.1, end: 0),

                      // 验证码输入框和记住密码（带淡入动画）
                      Row(
                        children: [
                          Expanded(
                            child:
                                TextField(
                                      controller: _captcha,
                                      style: theme.textTheme.bodyMedium,
                                      decoration: InputDecoration(
                                        labelText: l10n.captcha,
                                        labelStyle: theme.textTheme.bodyMedium,
                                        prefixIcon: const Icon(
                                          Icons.verified_outlined,
                                          size: 20,
                                        ),
                                        // ✅ 白色背景：盖住登录页背景图
                                        filled: true,
                                        fillColor: Colors.white,
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        isDense: true,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 10,
                                            ),
                                      ),
                                    )
                                    .animate()
                                    .fadeIn(duration: 300.ms, delay: 200.ms)
                                    .slideY(begin: -0.1, end: 0),
                          ),
                          const SizedBox(width: 8),
                          // 验证码图片（模拟）
                          GestureDetector(
                            onTap: _refreshCaptcha,
                            child: SizedBox(
                              width: 90,
                              height: 40, // ✅ 与验证码输入框高度一致
                              child: Container(
                                decoration: BoxDecoration(
                                  color:
                                      theme.colorScheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: theme.colorScheme.outline,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    _captchaCode,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.primary,
                                      letterSpacing: 3,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // 记住密码选择框
                      Row(
                        children: [
                          Transform.scale(
                            // ✅ 更小的选择框
                            scale: 0.82,
                            child: Checkbox(
                              value: _rememberPassword,
                              onChanged: (value) {
                                setState(() {
                                  _rememberPassword = value ?? false;
                                });
                              },
                              activeColor: theme.colorScheme.primary,
                              shape: const CircleBorder(), // 圆形选择框
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                          Text(
                            'Remember Password',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ).animate().fadeIn(duration: 300.ms, delay: 200.ms),

                      // 让“Remember Password”更靠近上方输入框
                      const SizedBox(height: 40),

                      // 协议勾选框（带淡入动画）
                      Row(
                        children: [
                          Transform.scale(
                            scale: 0.82,
                            child: Checkbox(
                              value: _agreeToTerms,
                              onChanged: (value) {
                                setState(() {
                                  _agreeToTerms = value ?? false;
                                });
                              },
                              activeColor: theme.colorScheme.primary,
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                          Expanded(
                            // 隐私策略：只能点 checkbox 才能勾选；文本区域不再切换勾选状态
                            child: Builder(
                              builder: (context) {
                                final recognizer = TapGestureRecognizer()
                                  ..onTap = () => context.pushRoute(
                                    const PrivacyPolicyRoute(),
                                  );
                                return RichText(
                                  text: TextSpan(
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurface,
                                    ),
                                    children: [
                                      const TextSpan(
                                        text: 'I have read and agree to ',
                                      ),
                                      TextSpan(
                                        text: 'Privacy Policy',
                                        style: TextStyle(
                                          color: theme.colorScheme.primary,
                                          decoration: TextDecoration.underline,
                                        ),
                                        recognizer: recognizer,
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ).animate().fadeIn(duration: 300.ms, delay: 300.ms),

                      // 让“隐私策略”更靠近登录按钮
                      const SizedBox(height: 8),

                      // 登录按钮（带淡入和点击动画）
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child:
                            ElevatedButton(
                                  onPressed: (isLoading || !_agreeToTerms)
                                      ? null
                                      : () async {
                                          // 1) 前端校验：邮箱格式
                                          if (!_isValidEmail(_email.text)) {
                                            if (!context.mounted) return;
                                            AppSnackBar.show(
                                              context,
                                              message:
                                                  'Please enter a valid email address',
                                              backgroundColor: Colors.red,
                                            );
                                            return;
                                          }

                                          // 验证码验证（简单模拟）
                                          if (_captcha.text.toUpperCase() !=
                                              _captchaCode) {
                                            if (!context.mounted) return;
                                            AppSnackBar.show(
                                              context,
                                              message: 'Invalid captcha',
                                              backgroundColor: Colors.red,
                                            );
                                            _refreshCaptcha();
                                            return;
                                          }

                                          // 调用登录逻辑
                                          final ok = await ref
                                              .read(
                                                authNotifierProvider.notifier,
                                              )
                                              .login(
                                                _email.text,
                                                _password.text,
                                              );
                                          if (!context.mounted) return;
                                          if (ok) {
                                            // 保存账号密码（如果勾选了记住密码）
                                            _saveCredentials();
                                            // ✅ 立即写入内存 Token，避免首次跳转被 AuthGuard 判定未登录
                                            AuthSession.instance.token = ref
                                                .read(authNotifierProvider)
                                                .valueOrNull
                                                ?.value;
                                            AppSnackBar.show(
                                              context,
                                              message: l10n.loginSuccess,
                                            );
                                            context.replaceRoute(
                                              const HomeRoute(),
                                            );
                                          } else {
                                            AppSnackBar.show(
                                              context,
                                              message: l10n.loginFailed,
                                              backgroundColor: Colors.red,
                                            );
                                          }
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: theme.colorScheme.secondary,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: isLoading
                                      ? SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                  theme.colorScheme.secondary,
                                                ),
                                          ),
                                        )
                                      :  Text(
                                          l10n.login,
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                                color:
                                                    Colors.white,
                                                fontWeight: FontWeight.w800,
                                                letterSpacing: 0.2,
                                              ),
                                        )
                                     
                                )
                      ),

                      const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

@RoutePage()
/// 主页（包含底部 Tab：Home、Station、Alarm、Setting）
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    // 获取告警数量
    final alarms = ref.watch(
      alarmListNotifierProvider(stationId: null, level: null, deviceId: null, keyword: null),
    );
    final alarmCount = alarms.valueOrNull?.length ?? 0;
    
    return AutoTabsRouter(
      routes: [
        const HomeTabRoute(),
        StationListRoute(), // 移除const，因为现在接受可选参数initialTabIndex
        AlarmListRoute(),
        const SettingsRoute(),
      ],
      builder: (context, child) {
        final tabsRouter = AutoTabsRouter.of(context);
        return Scaffold(
          body: SafeArea(child: child),
          bottomNavigationBar: NavigationBar(
            // 通过 AutoTabsRouter 控制选中的 Tab
            selectedIndex: tabsRouter.activeIndex,
            onDestinationSelected: tabsRouter.setActiveIndex,
            backgroundColor: theme.colorScheme.surface,
            indicatorColor: theme.colorScheme.primaryContainer,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.dashboard_outlined),
                selectedIcon: const Icon(Icons.dashboard),
                label: l10n.home,
              ),
              NavigationDestination(
                icon: const Icon(Icons.bolt_outlined),
                selectedIcon: const Icon(Icons.bolt),
                label: l10n.station,
              ),
              NavigationDestination(
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(Icons.warning_outlined),
                    if (alarmCount > 0)
                      Positioned(
                        right: -6,
                        top: -6,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Text(
                            alarmCount > 99 ? '99+' : '$alarmCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
                selectedIcon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(Icons.warning),
                    if (alarmCount > 0)
                      Positioned(
                        right: -6,
                        top: -6,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Text(
                            alarmCount > 99 ? '99+' : '$alarmCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
                label: l10n.warning,
              ),
              NavigationDestination(
                icon: const Icon(Icons.settings_outlined),
                selectedIcon: const Icon(Icons.settings),
                label: l10n.settings,
              ),
            ],
          ),
        );
      },
    );
  }
}

@RoutePage()
/// 设备列表页
class DeviceListPage extends ConsumerWidget {
  const DeviceListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    // 订阅设备列表异步状态
    final devices = ref.watch(deviceListNotifierProvider);
    return devices.when(
      loading: () => const LoadingView(),
      error: (e, _) => ErrorView(
        message: e.toString(),
        onRetry: () => ref.read(deviceListNotifierProvider.notifier).refresh(),
      ),
      data: (list) {
        if (list.isEmpty) return EmptyView(message: l10n.empty);
        return RefreshIndicator(
          onRefresh: () =>
              ref.read(deviceListNotifierProvider.notifier).refresh(),
          child: ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            separatorBuilder: (context, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final d = list[index];
              return DeviceCard(
                name: d.name,
                isOnline: d.isOnline,
                signalStrength: d.signalStrength,
                onlineLabel: l10n.online,
                offlineLabel: l10n.offline,
                signalLabel: l10n.signal,
                // 跳转到详情页，传递设备 id
                onTap: () => context.pushRoute(DeviceDetailRoute(id: d.id)),
              );
            },
          ),
        );
      },
    );
  }
}

@RoutePage()
/// 设备详情页
class DeviceDetailPage extends ConsumerWidget {
  const DeviceDetailPage({super.key, @pathParam required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    // family Provider：根据 id 拉取单个设备详情
    final detail = ref.watch(deviceDetailProvider(id));
    return detail.when(
      loading: () => const LoadingView(),
      error: (e, _) => ErrorView(
        message: e.toString(),
        onRetry: () => ref.refresh(deviceDetailProvider(id)),
      ),
      data: (d) => Scaffold(
        appBar: AppBar(title: Text('${l10n.deviceDetail}: ${d.name}')),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      d.isOnline ? Icons.online_prediction : Icons.offline_bolt,
                      color: d.isOnline ? Colors.green : Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    Text(d.isOnline ? l10n.online : l10n.offline),
                  ],
                ),
                const SizedBox(height: 12),
                Text('${l10n.signal}: ${d.signalStrength}%'),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    // 这里可以接入实际控制命令（如开关）
                    onPressed: () {},
                    icon: const Icon(Icons.power_settings_new),
                    label: const Text('Control'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

@RoutePage()
/// 设置页（用户信息、主题与语言）
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    // 模拟用户名（实际项目中应从认证状态获取）
    const userName = 'John Doe'; // 示例：名+姓，有空格

    return Scaffold(
      appBar: AppBar(), // 去掉title
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // 用户信息卡片
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 头像（放大）
                    AvatarWidget(userName: userName, size: 80),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8), // 让用户名偏下一些
                          // 用户名称（与头像对齐）
                          Text(
                            userName,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 12),
                          // 所属组织（图标+文字，显示在头像下面）
                          Row(
                            children: [
                              Icon(
                                Icons.apartment,
                                size: 14, // 缩小图标
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Solar Energy Group',
                                style: theme.textTheme.bodySmall?.copyWith( // 缩小字体
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          // 权限（图标+文字，显示在头像下面）
                          Row(
                            children: [
                              Icon(
                                Icons.security,
                                size: 14, // 缩小图标
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Administrator',
                                style: theme.textTheme.bodySmall?.copyWith( // 缩小字体
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Account模块
            Text(
              'Account',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  _SettingsListItem(
                    icon: Icons.person_outline,
                    title: 'User Details',
                    onTap: () {
                      context.pushRoute(const UserDetailRoute());
                    },
                  ),
                  const Divider(height: 1),
                  _SettingsListItem(
                    icon: Icons.lock_outline,
                    title: 'Change Password',
                    onTap: () {
                      context.pushRoute(const ChangePasswordRoute());
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // System模块
            Text(
              'System',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  _SettingsListItem(
                    icon: Icons.description_outlined,
                    title: l10n.usageStatement,
                    onTap: () {
                      context.pushRoute(const PrivacyPolicyRoute());
                    },
                  ),
                  const Divider(height: 1),
                  _SettingsListItem(
                    icon: Icons.share_outlined,
                    title: l10n.appShare,
                    onTap: () {
                      context.pushRoute(const AppShareRoute());
                    },
                  ),
                  const Divider(height: 1),
                  _SettingsListItem(
                    icon: Icons.info_outline,
                    title: l10n.about,
                    onTap: () {
                      context.pushRoute(const AboutRoute());
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // 退出登录按钮（红色，样式与登录按钮相同）
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: () {
                  ref.read(authNotifierProvider.notifier).logout();
                  AuthSession.instance.token = null;
                  if (context.mounted) {
                    context.replaceRoute(const LoginRoute());
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  l10n.logout,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 设置列表项组件
class _SettingsListItem extends StatelessWidget {
  const _SettingsListItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(icon, color: theme.colorScheme.primary),
      title: Text(title),
      trailing: Icon(
        Icons.chevron_right,
        color: theme.colorScheme.onSurfaceVariant,
      ),
      onTap: onTap,
    );
  }
}
