// 认证-状态管理（Riverpod）
//
// 简化架构：Provider → Service → API
// 注意：本地存储（AuthLocalDataSource）保留独立，因为它是基础设施层。
import 'package:ems_mobile/core/network/dio_client.dart';
import 'package:ems_mobile/features/auth/data/datasources/local/auth_local_data_source.dart';
import 'package:ems_mobile/features/auth/models/auth_token.dart';
import 'package:ems_mobile/features/auth/services/auth_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:riverpod/riverpod.dart' show Ref;

part 'auth_providers.g.dart';

/// 提供 Dio 客户端实例
@riverpod
DioClient dioClient(Ref ref) => DioClient.instance;

/// 提供本地数据源实例
@riverpod
AuthLocalDataSource authLocal(Ref ref) => AuthLocalDataSource();

/// 提供认证服务实例
@riverpod
AuthService authService(Ref ref) => AuthService(
      ref.watch(dioClientProvider),
      ref.watch(authLocalProvider),
    );

/// 认证状态通知器：负责读取本地 Token、执行登录/登出并更新状态
@riverpod
class AuthNotifier extends _$AuthNotifier {
  @override
  /// 初始化时尝试读取本地 Token 以恢复会话
  Future<AuthToken?> build() async {
    final local = ref.watch(authLocalProvider);
    await local.init();
    final token = await ref.watch(authServiceProvider).getSavedToken();
    return token;
  }

  /// 执行登录：成功则更新状态并返回 true，失败返回 false
  Future<bool> login(String username, String password) async {
    state = const AsyncLoading();
    final result = await ref.read(authServiceProvider).login(
          username: username,
          password: password,
        );
    return result.when(
      success: (token) {
        state = AsyncData(token);
        return true;
      },
      failure: (e, s) {
        state = AsyncError(e, s ?? StackTrace.current);
        return false;
      },
    );
  }

  /// 登出并清空当前会话
  Future<void> logout() async {
    await ref.read(authServiceProvider).logout();
    state = const AsyncData(null);
  }

  /// 是否已登录（基于当前 Token 是否有效）
  bool get isLoggedIn => state.valueOrNull?.isValid == true;
}
