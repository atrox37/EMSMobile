// 网络拦截器与日志打印
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

// 用于网络日志打印的全局 Logger
final Logger networkLogger = Logger(
  printer: PrettyPrinter(methodCount: 0, noBoxingByDefault: true),
);

// 简单的请求/响应/错误日志拦截器
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    networkLogger.i('[REQ] ${options.method} ${options.uri}');
    if (options.headers.isNotEmpty) {
      networkLogger.d('Headers: ${options.headers}');
    }
    if (options.data != null) {
      networkLogger.d('Body: ${options.data}');
    }
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    networkLogger.i('[RES] ${response.statusCode} ${response.requestOptions.uri}');
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    networkLogger.e('[ERR] ${err.type} ${err.requestOptions.uri} ${err.message}');
    super.onError(err, handler);
  }
}

