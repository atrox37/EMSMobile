// 电站服务（合并 DataSource + Repository）
//
// 直接处理网络请求和业务逻辑，简化架构。
import 'dart:async';

import 'package:ems_mobile/core/network/dio_client.dart';
import 'package:ems_mobile/core/result/result.dart';
import 'package:ems_mobile/features/stations/models/station.dart';

/// 电站服务
///
/// 负责电站相关的数据获取和业务逻辑处理。
class StationService {
  StationService(this._dioClient);

  // 当前使用模拟数据，暂时未使用 _dioClient
  // TODO: 接入真实 API 时启用
  // ignore: unused_field
  final DioClient _dioClient;

  /// 获取电站列表
  ///
  /// 当前使用模拟数据，实际项目中应替换为真实 API 调用。
  Future<Result<List<Station>>> getStations() async {
    try {
      // TODO: 替换为真实 API 调用
      // final response = await _dioClient.dio.get('/stations');
      // final list = (response.data as List)
      //     .map((e) => Station.fromJson(e as Map<String, dynamic>))
      //     .toList();
      // return Result.success(list);

      // 模拟数据（临时）
      await Future<void>.delayed(const Duration(milliseconds: 500));
      final now = DateTime.now();
      final list = [
        Station(
          id: 'station-001',
          name: 'Industrial Energy Storage Station',
          type: 'Industrial and Commercial Energy Storage',
          status: 'normal',
          pvPower: 0,
          storagePower: 0,
          todayCharge: 989,
          todayDischarge: 0,
          installedCapacity: 215,
          realTimePower: 281,
          todayGeneration: 0,
          location: 'Feixi County',
          lastUpdate: now,
        ),
        Station(
          id: 'station-002',
          name: 'Household PV Station',
          type: 'Household Photovoltaic',
          status: 'normal',
          pvPower: 17.2,
          storagePower: 0,
          todayCharge: 0,
          todayDischarge: 0,
          installedCapacity: 50,
          realTimePower: 17.2,
          todayGeneration: 14.6,
          location: 'Hefei City',
          lastUpdate: now,
        ),
        Station(
          id: 'station-003',
          name: 'Distributed PV Station',
          type: 'Distributed Photovoltaic',
          status: 'normal',
          pvPower: 47.8,
          storagePower: 0,
          todayCharge: 0,
          todayDischarge: 0,
          installedCapacity: 408.51,
          realTimePower: 47.8,
          todayGeneration: 91.6,
          location: 'Wuhu City',
          lastUpdate: now,
        ),
        Station(
          id: 'station-004',
          name: 'Commercial Storage Station',
          type: 'Industrial and Commercial Energy Storage',
          status: 'alarm',
          pvPower: 0,
          storagePower: 120,
          todayCharge: 856,
          todayDischarge: 234,
          installedCapacity: 300,
          realTimePower: 120,
          todayGeneration: 0,
          location: 'Bengbu City',
          lastUpdate: now,
        ),
        Station(
          id: 'station-005',
          name: 'Residential PV Station',
          type: 'Household Photovoltaic',
          status: 'normal',
          pvPower: 12.5,
          storagePower: 0,
          todayCharge: 0,
          todayDischarge: 0,
          installedCapacity: 30,
          realTimePower: 12.5,
          todayGeneration: 8.3,
          location: 'Maanshan City',
          lastUpdate: now,
        ),
        Station(
          id: 'station-006',
          name: 'Factory PV Station',
          type: 'Distributed Photovoltaic',
          status: 'fault',
          pvPower: 0,
          storagePower: 0,
          todayCharge: 0,
          todayDischarge: 0,
          installedCapacity: 500,
          realTimePower: 0,
          todayGeneration: 0,
          location: 'Tongling City',
          lastUpdate: now,
        ),
        Station(
          id: 'station-007',
          name: 'Hybrid Energy Station',
          type: 'Industrial and Commercial Energy Storage',
          status: 'normal',
          pvPower: 85.3,
          storagePower: 65,
          todayCharge: 456,
          todayDischarge: 189,
          installedCapacity: 250,
          realTimePower: 150.3,
          todayGeneration: 125.6,
          location: 'Anqing City',
          lastUpdate: now,
        ),
        Station(
          id: 'station-008',
          name: 'Community PV Station',
          type: 'Distributed Photovoltaic',
          status: 'normal',
          pvPower: 35.2,
          storagePower: 0,
          todayCharge: 0,
          todayDischarge: 0,
          installedCapacity: 200,
          realTimePower: 35.2,
          todayGeneration: 68.9,
          location: 'Chuzhou City',
          lastUpdate: now,
        ),
        Station(
          id: 'station-009',
          name: 'Warehouse Storage Station',
          type: 'Industrial and Commercial Energy Storage',
          status: 'offline',
          pvPower: 0,
          storagePower: 0,
          todayCharge: 0,
          todayDischarge: 0,
          installedCapacity: 180,
          realTimePower: 0,
          todayGeneration: 0,
          location: 'Fuyang City',
          lastUpdate: now,
        ),
        Station(
          id: 'station-010',
          name: 'School PV Station',
          type: 'Distributed Photovoltaic',
          status: 'normal',
          pvPower: 28.7,
          storagePower: 0,
          todayCharge: 0,
          todayDischarge: 0,
          installedCapacity: 150,
          realTimePower: 28.7,
          todayGeneration: 52.4,
          location: 'Xuancheng City',
          lastUpdate: now,
        ),
      ];
      return Result.success(list);
    } catch (e, s) {
      return Result.failure(e, s);
    }
  }

  /// 获取电站详情
  ///
  /// 当前使用模拟数据，实际项目中应替换为真实 API 调用。
  Future<Result<Station>> getStationDetail(String id) async {
    try {
      // TODO: 替换为真实 API 调用
      // final response = await _dioClient.dio.get('/stations/$id');
      // final station = Station.fromJson(response.data as Map<String, dynamic>);
      // return Result.success(station);

      // 模拟数据（临时）
      await Future<void>.delayed(const Duration(milliseconds: 400));
      final now = DateTime.now();
      final station = Station(
        id: id,
        name: 'Industrial and Commercial Energy Storage Demo Station',
        type: 'Industrial and Commercial Energy Storage',
        status: 'normal',
        pvPower: 0,
        storagePower: 0,
        todayCharge: 989,
        todayDischarge: 0,
        installedCapacity: 215,
        realTimePower: 281,
        todayGeneration: 0,
        location: 'Feixi County',
        lastUpdate: now,
      );
      return Result.success(station);
    } catch (e, s) {
      return Result.failure(e, s);
    }
  }
}

