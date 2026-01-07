// 首页服务（合并 DataSource + Repository）
//
// 直接处理网络请求和业务逻辑，简化架构。
import 'dart:async';

import 'package:ems_mobile/core/network/dio_client.dart';
import 'package:ems_mobile/core/result/result.dart';
import 'package:ems_mobile/features/home/models/home_stats.dart';
import 'package:ems_mobile/features/stations/services/station_service.dart';

/// 首页服务
///
/// 负责首页相关的数据获取和业务逻辑处理。
class HomeService {
  HomeService(this._dioClient, this._stationService);

  // 当前使用模拟数据，暂时未使用 _dioClient
  // TODO: 接入真实 API 时启用
  // ignore: unused_field
  final DioClient _dioClient;
  final StationService _stationService;

  /// 获取首页统计数据
  ///
  /// 当前使用模拟数据，实际项目中应替换为真实 API 调用。
  Future<Result<HomeStats>> getHomeStats() async {
    try {
      // TODO: 替换为真实 API 调用
      // final response = await _dioClient.dio.get('/home/stats');
      // final stats = HomeStats.fromJson(response.data as Map<String, dynamic>);
      // return Result.success(stats);

      // 模拟数据（临时）
      await Future<void>.delayed(const Duration(milliseconds: 500));

      // 获取电站列表并统计状态
      final stationsResult = await _stationService.getStations();
      
      int normal = 0;
      int offline = 0;
      int fault = 0;
      int alarm = 0;
      
      stationsResult.when(
        success: (stations) {
          for (final station in stations) {
            switch (station.status) {
              case 'normal':
                normal++;
                break;
              case 'offline':
                offline++;
                break;
              case 'fault':
                fault++;
                break;
              case 'alarm':
                alarm++;
                break;
            }
          }
        },
        failure: (_, __) {
          // 如果获取失败，使用默认值
        },
      );

      final stats = HomeStats(
        todaySavings: 59.19,
        totalSavings: 112700.0,
        stationStatus: StationStatus(
          normal: normal,
          offline: offline,
          fault: fault,
          alarm: alarm,
        ),
      );
      return Result.success(stats);
    } catch (e, s) {
      return Result.failure(e, s);
    }
  }
}

