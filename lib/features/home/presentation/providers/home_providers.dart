// 首页-状态管理（Riverpod）
//
// 简化架构：Provider → Service → API
import 'package:ems_mobile/core/network/dio_client.dart';
import 'package:ems_mobile/features/home/models/home_stats.dart';
import 'package:ems_mobile/features/home/services/home_service.dart';
import 'package:ems_mobile/features/stations/services/station_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:riverpod/riverpod.dart' show Ref;

part 'home_providers.g.dart';

/// 提供 Dio 客户端实例
@riverpod
DioClient dioClient(Ref ref) => DioClient.instance;

/// 提供电站服务实例
@riverpod
StationService stationService(Ref ref) =>
    StationService(ref.watch(dioClientProvider));

/// 提供首页服务实例
@riverpod
HomeService homeService(Ref ref) => HomeService(
      ref.watch(dioClientProvider),
      ref.watch(stationServiceProvider),
    );

/// 首页统计数据通知器
@riverpod
class HomeStatsNotifier extends _$HomeStatsNotifier {
  @override
  Future<HomeStats> build() async {
    final res = await ref.watch(homeServiceProvider).getHomeStats();
    return res.when(
      success: (stats) => stats,
      failure: (e, s) => Future.error(e, s ?? StackTrace.current),
    );
  }

  /// 手动刷新统计数据
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await build());
  }
}
