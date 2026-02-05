
import 'package:dartz/dartz.dart';
import 'package:shakti_user_app/core/error/failures.dart';
import 'package:shakti_user_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:shakti_user_app/features/auth/data/models/device_info_model.dart';
import 'package:shakti_user_app/features/auth/data/models/login_model.dart';
import 'package:shakti_user_app/features/auth/domain/entities/device_info_entity.dart';
import 'package:shakti_user_app/features/auth/domain/entities/login_entity.dart';
import 'package:shakti_user_app/features/auth/domain/entities/login_response_entity.dart';
import 'package:shakti_user_app/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl extends AuthRepository{
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, LoginResponseEntity>> login(LoginEntity entity) async{
    try{
      final model = LoginModel(
          password: entity.password,
          username: entity.username,
          appVersion: entity.appVersion,
          requestFromDevice: entity.requestFromDevice,
          requestFromDeviceId: entity.requestFromDeviceId,
          requestFromIp: entity.requestFromIp
      );
      final response = await remoteDataSource.logon(model);
      return Right(response);
    }catch(e){
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> sendDeviceInfo(DeviceInfoEntity entity) async{
    try{
      final model = DeviceInfoModel(
          deviceId: entity.deviceId,
          username: entity.username,
          deviceType: entity.deviceType,
          deviceToken: entity.deviceToken,
          osVersion: entity.osVersion,
          appVersion: entity.appVersion
      );
      final result = await remoteDataSource.sendDeviceInfo(model);
      return Right(result);
    }catch(e){
      return Left(ServerFailure(e.toString()));
    }
  }

}