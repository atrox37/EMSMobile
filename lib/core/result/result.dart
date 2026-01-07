// 结果类型（成功/失败）
//
// 使用 `freezed` 定义不可变联合类型（类似 TS 的联合类型）：
// - `success(data)`：成功时携带数据；
// - `failure(error, stackTrace?)`：失败时携带错误与可选堆栈。
//
// 使用方式（示例）：
// final res = await repository.fetch();
// res.when(
//   success: (data) => ...,
//   failure: (e, s) => ...,
// );
import 'package:freezed_annotation/freezed_annotation.dart';

part 'result.freezed.dart';

@freezed
class Result<T> with _$Result<T> {
  const factory Result.success(T data) = Success<T>;
  const factory Result.failure(Object error, [StackTrace? stackTrace]) = Failure<T>;
}

