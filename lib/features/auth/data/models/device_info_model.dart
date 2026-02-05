import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:shakti_user_app/features/auth/domain/entities/device_info_entity.dart';

part 'device_info_model.g.dart';

@JsonSerializable()
class DeviceInfoModel extends DeviceInfoEntity {
  DeviceInfoModel(
      {required super.deviceId,
      required super.username,
      required super.deviceType,
      required super.deviceToken,
      required super.osVersion,
      required super.appVersion});

  factory DeviceInfoModel.fromJson(Map<String, dynamic> json) =>
      _$DeviceInfoModelFromJson(json);

  Map<String, dynamic> toJson() => _$DeviceInfoModelToJson(this);
}
