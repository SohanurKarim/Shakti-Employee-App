// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoginResponse _$LoginResponseFromJson(Map<String, dynamic> json) =>
    LoginResponse(
      isSuccessful: json['isSuccessful'] as bool,
      isFromReportServer: json['isFromReportServer'] as bool,
      message: json['message'] as String?,
      data: json['data'] as String?,
    );

Map<String, dynamic> _$LoginResponseToJson(LoginResponse instance) =>
    <String, dynamic>{
      'isSuccessful': instance.isSuccessful,
      'isFromReportServer': instance.isFromReportServer,
      'message': instance.message,
      'data': instance.data,
    };
