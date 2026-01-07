// 设备-状态管理（Riverpod）
//
// 简化架构：Provider → Service → API
import 'package:ems_mobile/core/network/dio_client.dart';
import 'package:ems_mobile/features/devices/models/device.dart';
import 'package:ems_mobile/features/devices/services/device_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:riverpod/riverpod.dart' show Ref;

part 'device_providers.g.dart';

/// 提供 Dio 客户端实例
@riverpod
DioClient dioClient(Ref ref) => DioClient.instance;

/// 提供设备服务实例
@riverpod
DeviceService deviceService(Ref ref) =>
    DeviceService(ref.watch(dioClientProvider));

/// 设备列表状态通知器
@riverpod
class DeviceListNotifier extends _$DeviceListNotifier {
  @override
  Future<List<Device>> build() async {
    final res = await ref.watch(deviceServiceProvider).getDevices();
    return res.when(
      success: (list) => list,
      failure: (e, s) => Future.error(e, s ?? StackTrace.current),
    );
  }

  /// 手动刷新设备列表
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await build());
  }
}

/// 设备详情状态通知器（family Provider）
@riverpod
Future<Device> deviceDetail(Ref ref, String id) async {
  final res = await ref.watch(deviceServiceProvider).getDeviceDetail(id);
  return res.when(
    success: (detail) => detail,
    failure: (e, s) => Future.error(e, s ?? StackTrace.current),
  );
}
