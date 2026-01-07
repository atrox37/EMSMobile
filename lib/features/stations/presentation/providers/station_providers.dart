// 电站-状态管理（Riverpod）
//
// 简化架构：Provider → Service → API
import 'package:ems_mobile/core/network/dio_client.dart';
import 'package:ems_mobile/features/stations/models/station.dart';
import 'package:ems_mobile/features/stations/services/station_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:riverpod/riverpod.dart' show Ref;

part 'station_providers.g.dart';

/// 提供 Dio 客户端实例
@riverpod
DioClient dioClient(Ref ref) => DioClient.instance;

/// 提供电站服务实例
@riverpod
StationService stationService(Ref ref) =>
    StationService(ref.watch(dioClientProvider));

/// 电站列表状态通知器
@riverpod
class StationListNotifier extends _$StationListNotifier {
  @override
  Future<List<Station>> build() async {
    final res = await ref.watch(stationServiceProvider).getStations();
    return res.when(
      success: (list) => list,
      failure: (e, s) => Future.error(e, s ?? StackTrace.current),
    );
  }

  /// 手动刷新电站列表
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await build());
  }
}

/// 电站详情状态通知器（family Provider）
@riverpod
Future<Station> stationDetail(Ref ref, String id) async {
  final res = await ref.watch(stationServiceProvider).getStationDetail(id);
  return res.when(
    success: (detail) => detail,
    failure: (e, s) => Future.error(e, s ?? StackTrace.current),
  );
}
