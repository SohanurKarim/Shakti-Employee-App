
import 'package:dartz/dartz.dart';
import 'package:shakti_user_app/core/error/failures.dart';
import 'package:shakti_user_app/features/auth/domain/entities/device_info_entity.dart';
import 'package:shakti_user_app/features/auth/domain/entities/login_entity.dart';
import 'package:shakti_user_app/features/auth/domain/entities/login_response_entity.dart';

abstract class AuthRepository{
  Future<Either<Failure, LoginResponseEntity>> login(LoginEntity entity);
  Future<Either<Failure, bool>> sendDeviceInfo(DeviceInfoEntity entity);
}