// 告警-状态管理（Riverpod）
//
// 简化架构：Provider → Service → API
import 'package:ems_mobile/core/network/dio_client.dart';
import 'package:ems_mobile/features/alarms/models/alarm.dart';
import 'package:ems_mobile/features/alarms/services/alarm_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:riverpod/riverpod.dart' show Ref;

part 'alarm_providers.g.dart';

/// 提供 Dio 客户端实例
@riverpod
DioClient dioClient(Ref ref) => DioClient.instance;

/// 提供告警服务实例
@riverpod
AlarmService alarmService(Ref ref) =>
    AlarmService(ref.watch(dioClientProvider));

/// 告警列表状态通知器（带筛选参数）
@riverpod
class AlarmListNotifier extends _$AlarmListNotifier {
  @override
  Future<List<Alarm>> build({
    String? stationId,
    String? level,
    String? deviceId,
    String? keyword,
  }) async {
    final res = await ref.watch(alarmServiceProvider).getAlarms(
          stationId: stationId,
          level: level,
          deviceId: deviceId,
          keyword: keyword,
        );
    return res.when(
      success: (list) => list,
      failure: (e, s) => Future.error(e, s ?? StackTrace.current),
    );
  }

  /// 手动刷新告警列表
  Future<void> refresh({
    String? stationId,
    String? level,
    String? deviceId,
    String? keyword,
  }) async {
    state = const AsyncLoading();
    state = AsyncData(await build(
      stationId: stationId,
      level: level,
      deviceId: deviceId,
      keyword: keyword,
    ));
  }
}
