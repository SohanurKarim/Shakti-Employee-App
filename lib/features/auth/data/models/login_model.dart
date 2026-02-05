
import 'package:shakti_user_app/features/auth/domain/entities/login_entity.dart';
import 'package:json_annotation/json_annotation.dart';
part 'login_model.g.dart';

@JsonSerializable()
class LoginModel extends LoginEntity{
  LoginModel({
    required super.password,
    required super.username,
    required super.appVersion,
    required super.requestFromDevice,
    required super.requestFromDeviceId,
    required super.requestFromIp
  });

  factory LoginModel.fromJson(Map<String, dynamic> json) => _$LoginModelFromJson(json);

  Map<String, dynamic> toJson() => _$LoginModelToJson(this);
}
