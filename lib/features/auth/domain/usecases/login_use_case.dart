
import 'package:dartz/dartz.dart';
import 'package:shakti_user_app/core/error/failures.dart';
import 'package:shakti_user_app/core/usecases/usecase.dart';
import 'package:shakti_user_app/features/auth/domain/entities/login_entity.dart';
import 'package:shakti_user_app/features/auth/domain/entities/login_response_entity.dart';
import 'package:shakti_user_app/features/auth/domain/repositories/auth_repository.dart';

class LoginUseCase implements UseCase<Either<Failure, LoginResponseEntity>, LoginEntity>{
  final AuthRepository repository;
  LoginUseCase(this.repository);

  @override
  Future<Either<Failure, LoginResponseEntity>> call(LoginEntity params) async{
    return await repository.login(params);
  }
}