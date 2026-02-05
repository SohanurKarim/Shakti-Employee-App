// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoginModel _$LoginModelFromJson(Map<String, dynamic> json) => LoginModel(
      password: json['password'] as String,
      username: json['username'] as String,
      appVersion: json['appVersion'] as String,
      requestFromDevice: json['requestFromDevice'] as String,
      requestFromDeviceId: json['requestFromDeviceId'] as String,
      requestFromIp: json['requestFromIp'] as String,
    );

Map<String, dynamic> _$LoginModelToJson(LoginModel instance) =>
    <String, dynamic>{
      'password': instance.password,
      'username': instance.username,
      'appVersion': instance.appVersion,
      'requestFromDevice': instance.requestFromDevice,
      'requestFromDeviceId': instance.requestFromDeviceId,
      'requestFromIp': instance.requestFromIp,
    };
