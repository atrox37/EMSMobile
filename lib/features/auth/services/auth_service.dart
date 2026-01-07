// 认证服务（合并 RemoteDataSource + Repository）
//
// 直接处理网络请求和业务逻辑，简化架构。
// 注意：本地存储（AuthLocalDataSource）保留独立，因为它是基础设施层。
import 'dart:async';

import 'package:ems_mobile/core/network/dio_client.dart';
import 'package:ems_mobile/core/result/result.dart';
import 'package:ems_mobile/features/auth/models/auth_token.dart';
import 'package:ems_mobile/features/auth/data/datasources/local/auth_local_data_source.dart';

/// 认证服务
///
/// 负责认证相关的网络请求和业务逻辑处理。
/// 本地存储通过 AuthLocalDataSource 处理。
class AuthService {
  AuthService(this._dioClient, this._localDataSource);

  // 当前使用模拟数据，暂时未使用 _dioClient
  // TODO: 接入真实 API 时启用
  // ignore: unused_field
  final DioClient _dioClient;
  final AuthLocalDataSource _localDataSource;

  /// 登录并保存 Token
  ///
  /// 当前使用模拟数据，实际项目中应替换为真实 API 调用。
  Future<Result<AuthToken>> login({
    required String username,
    required String password,
  }) async {
    try {
      // TODO: 替换为真实 API 调用
      // final response = await _dioClient.dio.post('/auth/login', data: {
      //   'username': username,
      //   'password': password,
      // });
      // final token = AuthToken(response.data['token'] as String);
      // await _localDataSource.saveToken(token.value);
      // return Result.success(token);

      // 模拟数据（临时）
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (username.isNotEmpty && password.isNotEmpty) {
        final tokenValue = 'mock-token-${DateTime.now().millisecondsSinceEpoch}';
        final token = AuthToken(tokenValue);
        await _localDataSource.saveToken(tokenValue);
        return Result.success(token);
      }
      throw Exception('Invalid credentials');
    } catch (e, s) {
      return Result.failure(e, s);
    }
  }

  /// 登出：清除本地 Token
  Future<void> logout() async {
    await _localDataSource.clearToken();
  }

  /// 清空已保存的 Token
  Future<void> clearToken() async {
    await _localDataSource.clearToken();
  }

  /// 读取本地 Token，若为空则返回 null
  Future<AuthToken?> getSavedToken() async {
    final token = _localDataSource.getToken();
    if (token == null || token.isEmpty) return null;
    return AuthToken(token);
  }

  /// 保存 Token 到本地存储
  Future<void> saveToken(AuthToken token) {
    return _localDataSource.saveToken(token.value);
  }
}

