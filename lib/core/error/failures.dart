// 失败类型统一封装
//
// 使用 `freezed` 定义常见失败类型，便于对错误做模式匹配与展示：
// - `network`：网络层失败（可含状态码/消息）；
// - `unauthorized`：未授权/登录态失效；
// - `server`：服务端异常；
// - `unknown`：未知错误。
//
// 在 UI 中配合 when() 使用更直观地展示错误文案。
import 'package:freezed_annotation/freezed_annotation.dart';

part 'failures.freezed.dart';

@freezed
class Failure with _$Failure {
  const factory Failure.network({int? statusCode, String? message}) = NetworkFailure;
  const factory Failure.unauthorized({String? message}) = UnauthorizedFailure;
  const factory Failure.server({String? message}) = ServerFailure;
  const factory Failure.unknown({String? message}) = UnknownFailure;
}

