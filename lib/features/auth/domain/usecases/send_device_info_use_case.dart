
import 'package:dartz/dartz.dart';
import 'package:shakti_user_app/core/error/failures.dart';
import 'package:shakti_user_app/core/usecases/usecase.dart';
import 'package:shakti_user_app/features/auth/domain/entities/device_info_entity.dart';
import 'package:shakti_user_app/features/auth/domain/repositories/auth_repository.dart';

class SendDeviceInfoUseCase implements UseCase<Either<Failure, bool>, DeviceInfoEntity> {
  final AuthRepository repository;

  SendDeviceInfoUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(DeviceInfoEntity params) async{
    return await repository.sendDeviceInfo(params);
  }

}