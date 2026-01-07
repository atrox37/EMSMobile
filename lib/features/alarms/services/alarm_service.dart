// 告警服务（合并 DataSource + Repository）
//
// 直接处理网络请求和业务逻辑，简化架构。
import 'dart:async';

import 'package:ems_mobile/core/network/dio_client.dart';
import 'package:ems_mobile/core/result/result.dart';
import 'package:ems_mobile/features/alarms/models/alarm.dart';

/// 告警服务
///
/// 负责告警相关的数据获取和业务逻辑处理。
class AlarmService {
  AlarmService(this._dioClient);

  // 当前使用模拟数据，暂时未使用 _dioClient
  // TODO: 接入真实 API 时启用
  // ignore: unused_field
  final DioClient _dioClient;

  /// 获取告警列表（带筛选参数）
  ///
  /// 当前使用模拟数据，实际项目中应替换为真实 API 调用。
  Future<Result<List<Alarm>>> getAlarms({
    String? stationId,
    String? level,
    String? deviceId,
    String? keyword,
  }) async {
    try {
      // TODO: 替换为真实 API 调用
      // final response = await _dioClient.dio.get('/alarms', queryParameters: {
      //   if (stationId != null) 'stationId': stationId,
      //   if (level != null) 'level': level,
      //   if (deviceId != null) 'deviceId': deviceId,
      //   if (keyword != null) 'keyword': keyword,
      // });
      // final list = (response.data as List)
      //     .map((e) => Alarm.fromJson(e as Map<String, dynamic>))
      //     .toList();
      // return Result.success(list);

      // 模拟数据（临时）
      await Future<void>.delayed(const Duration(milliseconds: 500));
      final now = DateTime.now();
      final alarms = [
        // Critical Alarms
        Alarm(
          id: 'alarm-001',
          type: 'Single Cell Overvoltage',
          level: 'critical',
          stationId: 'station-001',
          stationName: 'Industrial Energy Storage Station',
          deviceId: 'device-002',
          deviceName: 'ESS-Battery-Pack-1',
          message: 'Single Cell Overvoltage detected',
          timestamp: now.subtract(const Duration(hours: 1)),
          status: 'unresolved',
        ),
        Alarm(
          id: 'alarm-004',
          type: 'Battery Overcurrent',
          level: 'critical',
          stationId: 'station-001',
          stationName: 'Industrial Energy Storage Station',
          deviceId: 'device-003',
          deviceName: 'ESS-Battery-Pack-2',
          message: 'Battery Overcurrent protection triggered',
          timestamp: now.subtract(const Duration(minutes: 45)),
          status: 'unresolved',
        ),
        Alarm(
          id: 'alarm-005',
          type: 'System Communication Failure',
          level: 'critical',
          stationId: 'station-003',
          stationName: 'Distributed PV Station',
          deviceId: 'device-001',
          deviceName: 'PV-Inverter-A1',
          message: 'Communication timeout with inverter',
          timestamp: now.subtract(const Duration(minutes: 20)),
          status: 'unresolved',
        ),
        // Warning Alarms
        Alarm(
          id: 'alarm-002',
          type: 'Charge Overtemperature',
          level: 'warning',
          stationId: 'station-002',
          stationName: 'Household PV Station',
          deviceId: 'device-002',
          deviceName: 'ESS-Battery-Pack-1',
          message: 'Charge Overtemperature detected',
          timestamp: now.subtract(const Duration(minutes: 30)),
          status: 'unresolved',
        ),
        Alarm(
          id: 'alarm-006',
          type: 'Low Battery Capacity',
          level: 'warning',
          stationId: 'station-001',
          stationName: 'Industrial Energy Storage Station',
          deviceId: 'device-002',
          deviceName: 'ESS-Battery-Pack-1',
          message: 'Battery capacity below 20%',
          timestamp: now.subtract(const Duration(hours: 3)),
          status: 'unresolved',
        ),
        Alarm(
          id: 'alarm-007',
          type: 'PV Power Fluctuation',
          level: 'warning',
          stationId: 'station-003',
          stationName: 'Distributed PV Station',
          deviceId: 'device-001',
          deviceName: 'PV-Inverter-A1',
          message: 'PV power fluctuation detected',
          timestamp: now.subtract(const Duration(hours: 2)),
          status: 'unresolved',
        ),
        Alarm(
          id: 'alarm-008',
          type: 'Grid Voltage Abnormal',
          level: 'warning',
          stationId: 'station-002',
          stationName: 'Household PV Station',
          deviceId: 'device-001',
          deviceName: 'PV-Inverter-A1',
          message: 'Grid voltage out of normal range',
          timestamp: now.subtract(const Duration(minutes: 15)),
          status: 'unresolved',
        ),
        // Info Alarms
        Alarm(
          id: 'alarm-003',
          type: 'Single Cell Undervoltage',
          level: 'info',
          stationId: 'station-004',
          stationName: 'Commercial Storage Station',
          deviceId: 'device-005',
          deviceName: 'ESS-Battery-Pack-3',
          message: 'Single Cell Undervoltage detected',
          timestamp: now.subtract(const Duration(hours: 2)),
          status: 'unresolved',
        ),
        Alarm(
          id: 'alarm-009',
          type: 'Scheduled Maintenance Reminder',
          level: 'info',
          stationId: 'station-001',
          stationName: 'Industrial Energy Storage Station',
          deviceId: 'device-002',
          deviceName: 'ESS-Battery-Pack-1',
          message: 'Scheduled maintenance due in 7 days',
          timestamp: now.subtract(const Duration(days: 1)),
          status: 'unresolved',
        ),
        Alarm(
          id: 'alarm-010',
          type: 'Data Backup Completed',
          level: 'info',
          stationId: 'station-003',
          stationName: 'Distributed PV Station',
          deviceId: 'device-001',
          deviceName: 'PV-Inverter-A1',
          message: 'Daily data backup completed successfully',
          timestamp: now.subtract(const Duration(hours: 6)),
          status: 'unresolved',
        ),
        Alarm(
          id: 'alarm-011',
          type: 'Performance Optimization Suggestion',
          level: 'info',
          stationId: 'station-002',
          stationName: 'Household PV Station',
          deviceId: 'device-001',
          deviceName: 'PV-Inverter-A1',
          message: 'System performance can be optimized',
          timestamp: now.subtract(const Duration(hours: 4)),
          status: 'unresolved',
        ),
      ];

      // 简单的筛选逻辑（实际项目中应在后端完成）
      var filtered = alarms;
      if (stationId != null) {
        filtered = filtered.where((a) => a.stationId == stationId).toList();
      }
      if (level != null) {
        // 支持新旧等级名称的映射
        filtered = filtered.where((a) {
          if (level == 'critical') {
            return a.level == 'critical' || a.level == 'severe';
          } else if (level == 'info') {
            return a.level == 'info' || a.level == 'normal';
          } else {
            return a.level == level;
          }
        }).toList();
      }
      if (deviceId != null) {
        filtered = filtered.where((a) => a.deviceId == deviceId).toList();
      }
      if (keyword != null && keyword.isNotEmpty) {
        final lowerKeyword = keyword.toLowerCase();
        filtered = filtered.where((a) =>
            a.type.toLowerCase().contains(lowerKeyword) ||
            a.message.toLowerCase().contains(lowerKeyword)).toList();
      }

      return Result.success(filtered);
    } catch (e, s) {
      return Result.failure(e, s);
    }
  }
}

