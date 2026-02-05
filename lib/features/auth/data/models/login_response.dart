
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:shakti_user_app/features/auth/domain/entities/login_response_entity.dart';
part 'login_response.g.dart';
@JsonSerializable()
class LoginResponse extends LoginResponseEntity{
  LoginResponse({
    required super.isSuccessful,
    required super.isFromReportServer,
    super.message,
    super.data
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) => _$LoginResponseFromJson(json);

  Map<String, dynamic> toJson() => _$LoginResponseToJson(this);

}
