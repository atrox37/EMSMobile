// 设备服务（合并 DataSource + Repository）
//
// 直接处理网络请求和业务逻辑，简化架构。
import 'dart:async';

import 'package:ems_mobile/core/network/dio_client.dart';
import 'package:ems_mobile/core/result/result.dart';
import 'package:ems_mobile/features/devices/models/device.dart';

/// 设备服务
///
/// 负责设备相关的数据获取和业务逻辑处理。
class DeviceService {
  DeviceService(this._dioClient);

  // 当前使用模拟数据，暂时未使用 _dioClient
  // TODO: 接入真实 API 时启用
  // ignore: unused_field
  final DioClient _dioClient;

  /// 获取设备列表
  ///
  /// 当前使用模拟数据，实际项目中应替换为真实 API 调用。
  Future<Result<List<Device>>> getDevices() async {
    try {
      // TODO: 替换为真实 API 调用
      // final response = await _dioClient.dio.get('/devices');
      // final list = (response.data as List)
      //     .map((e) => Device.fromJson(e as Map<String, dynamic>))
      //     .toList();
      // return Result.success(list);

      // 模拟数据（临时）
      await Future<void>.delayed(const Duration(milliseconds: 500));
      final now = DateTime.now();
      final list = [
        Device(
          id: 'dev-001',
          name: 'Pump A',
          isOnline: true,
          signalStrength: 92,
          lastSeen: now,
        ),
        Device(
          id: 'dev-002',
          name: 'Sensor B',
          isOnline: false,
          signalStrength: 0,
          lastSeen: now.subtract(const Duration(minutes: 12)),
        ),
        Device(
          id: 'dev-003',
          name: 'Gateway C',
          isOnline: true,
          signalStrength: 67,
          lastSeen: now.subtract(const Duration(minutes: 1)),
        ),
      ];
      return Result.success(list);
    } catch (e, s) {
      return Result.failure(e, s);
    }
  }

  /// 获取设备详情
  ///
  /// 当前使用模拟数据，实际项目中应替换为真实 API 调用。
  Future<Result<Device>> getDeviceDetail(String id) async {
    try {
      // TODO: 替换为真实 API 调用
      // final response = await _dioClient.dio.get('/devices/$id');
      // final device = Device.fromJson(response.data as Map<String, dynamic>);
      // return Result.success(device);

      // 模拟数据（临时）
      await Future<void>.delayed(const Duration(milliseconds: 400));
      final device = Device(
        id: id,
        name: 'Device $id',
        isOnline: true,
        signalStrength: 75,
        lastSeen: DateTime.now(),
      );
      return Result.success(device);
    } catch (e, s) {
      return Result.failure(e, s);
    }
  }
}

