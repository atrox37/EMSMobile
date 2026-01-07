import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:auto_route/auto_route.dart';
import 'package:ems_mobile/l10n/app_localizations.dart';
import 'package:ems_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:ems_mobile/core/widgets/common/app_snack_bar.dart';
import 'package:ems_mobile/features/auth/data/datasources/local/auth_local_data_source.dart';
import 'package:ems_mobile/app/router/app_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter/gestures.dart';

/// 使用说明页面（与登录页面相同的内容）
@RoutePage()
class UsageStatementPage extends ConsumerStatefulWidget {
  const UsageStatementPage({super.key});

  @override
  ConsumerState<UsageStatementPage> createState() => _UsageStatementPageState();
}

class _UsageStatementPageState extends ConsumerState<UsageStatementPage> {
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
      appBar: AppBar(
        title: Text(l10n.usageStatement),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            // 登录页背景：Solar V Outline（淡淡一层，不影响可读性）
            Positioned.fill(
              child: IgnorePointer(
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
                    // 登录页 Logo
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
                    // 邮箱输入框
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
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        helperText: ' ',
                      ),
                    )
                        .animate()
                        .fadeIn(duration: 300.ms)
                        .slideY(begin: -0.1, end: 0),
                    // 密码输入框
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
                    // 验证码输入框和记住密码
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _captcha,
                            style: theme.textTheme.bodyMedium,
                            decoration: InputDecoration(
                              labelText: l10n.captcha,
                              labelStyle: theme.textTheme.bodyMedium,
                              prefixIcon: const Icon(
                                Icons.verified_outlined,
                                size: 20,
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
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
                            height: 40,
                            child: Container(
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surfaceContainerHighest,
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
                          scale: 0.82,
                          child: Checkbox(
                            value: _rememberPassword,
                            onChanged: (value) {
                              setState(() {
                                _rememberPassword = value ?? false;
                              });
                            },
                            activeColor: theme.colorScheme.primary,
                            shape: const CircleBorder(),
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                        Text(
                          'Remember Password',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ).animate().fadeIn(duration: 300.ms, delay: 200.ms),
                    const SizedBox(height: 40),
                    // 协议勾选框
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
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                        Expanded(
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
                    const SizedBox(height: 8),
                    // 登录按钮
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton(
                        onPressed: (isLoading || !_agreeToTerms)
                            ? null
                            : () async {
                                if (!_isValidEmail(_email.text)) {
                                  if (!context.mounted) return;
                                  AppSnackBar.show(
                                    context,
                                    message: 'Please enter a valid email address',
                                    backgroundColor: Colors.red,
                                  );
                                  return;
                                }
                                if (_captcha.text.toUpperCase() != _captchaCode) {
                                  if (!context.mounted) return;
                                  AppSnackBar.show(
                                    context,
                                    message: 'Invalid captcha',
                                    backgroundColor: Colors.red,
                                  );
                                  _refreshCaptcha();
                                  return;
                                }
                                final ok = await ref
                                    .read(authNotifierProvider.notifier)
                                    .login(
                                      _email.text,
                                      _password.text,
                                    );
                                if (!context.mounted) return;
                                if (ok) {
                                  _saveCredentials();
                                  AppSnackBar.show(
                                    context,
                                    message: l10n.loginSuccess,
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
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    theme.colorScheme.secondary,
                                  ),
                                ),
                              )
                            : Text(
                                l10n.login,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.2,
                                ),
                              ),
                      ),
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

