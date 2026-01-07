import 'package:json_annotation/json_annotation.dart';

part 'auth_token.g.dart';

/// 认证 Token 模型（合并 Entity + Model）
///
/// 包含 JSON 序列化和业务逻辑，直接用于业务层。
@JsonSerializable()
class AuthToken {
  const AuthToken(this.value);

  final String value;

  /// 从 JSON 构造认证 Token 模型
  factory AuthToken.fromJson(Map<String, dynamic> json) => _$AuthTokenFromJson(json);

  /// 转为 JSON
  Map<String, dynamic> toJson() => _$AuthTokenToJson(this);

  /// Token 是否有效（非空）
  bool get isValid => value.isNotEmpty;
}

