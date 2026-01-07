// 认证-本地数据源
//
// 负责使用 Hive 持久化与读取本地的 Token。
// - `init`：初始化 Hive 并打开存储 Box。
// - `saveToken`：保存 Token 字符串。
// - `getToken`：读取已保存的 Token（可能为 null）。
// - `clearToken`：清除已保存的 Token。
import 'package:hive_flutter/hive_flutter.dart';

/// 本地认证数据源，封装 Token 的本地存取逻辑
class AuthLocalDataSource {
  static const String _boxName = 'auth_box';
  static const String _tokenKey = 'token';
  static const String _emailKey = 'saved_email';
  static const String _passwordKey = 'saved_password';
  static const String _rememberPasswordKey = 'remember_password';

  /// 初始化 Hive，并打开存储 Token 的 Box
  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_boxName);
  }

  /// 将 Token 写入本地存储
  Future<void> saveToken(String token) async {
    final box = Hive.box(_boxName);
    await box.put(_tokenKey, token);
  }

  /// 从本地读取 Token，若不存在则返回 null
  String? getToken() {
    final box = Hive.box(_boxName);
    return box.get(_tokenKey) as String?;
  }

  /// 清除本地已保存的 Token
  Future<void> clearToken() async {
    final box = Hive.box(_boxName);
    await box.delete(_tokenKey);
  }

  /// 保存账号密码（如果勾选了记住密码）
  Future<void> saveCredentials(String email, String password, bool rememberPassword) async {
    final box = Hive.box(_boxName);
    await box.put(_rememberPasswordKey, rememberPassword);
    if (rememberPassword) {
      await box.put(_emailKey, email);
      await box.put(_passwordKey, password);
    } else {
      await box.delete(_emailKey);
      await box.delete(_passwordKey);
    }
  }

  /// 获取保存的账号密码
  Map<String, String?> getSavedCredentials() {
    final box = Hive.box(_boxName);
    final rememberPassword = box.get(_rememberPasswordKey) as bool? ?? false;
    if (rememberPassword) {
      return {
        'email': box.get(_emailKey) as String?,
        'password': box.get(_passwordKey) as String?,
      };
    }
    return {'email': null, 'password': null};
  }

  /// 是否勾选了记住密码
  bool getRememberPassword() {
    final box = Hive.box(_boxName);
    return box.get(_rememberPasswordKey) as bool? ?? false;
  }
}

