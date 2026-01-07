// 网络客户端（Dio 封装）
//
// 统一初始化 `Dio` 实例与基础配置：
// - `baseUrl` 从编译参数 API_BASE_URL 读取（默认 https://mock.api）
// - 超时时间、Content-Type、响应类型等
// - 全局拦截器（日志打印等）
import 'package:dio/dio.dart';

import 'interceptors.dart';

// 提供全局可复用的 Dio 客户端实例
class DioClient {
  DioClient._internal()
      : _dio = Dio(
          BaseOptions(
            baseUrl: const String.fromEnvironment('API_BASE_URL', defaultValue: 'https://mock.api'),
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 20),
            sendTimeout: const Duration(seconds: 20),
            contentType: 'application/json',
            responseType: ResponseType.json,
          ),
        )..interceptors.addAll([
            LoggingInterceptor(),
          ]);

  static final DioClient instance = DioClient._internal();

  final Dio _dio;

  Dio get dio => _dio;
}

