import 'package:dartz/dartz.dart';
import 'package:call_recording/core/error/failures.dart';
import 'package:call_recording/domain/entities/user_entity.dart';
import 'package:call_recording/domain/repositories/auth_repository.dart';

abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

class LoginParams {
  final String email;
  final String password;

  LoginParams({required this.email, required this.password});
}

class LoginUsecase implements UseCase<UserEntity, LoginParams> {
  final AuthRepository repository;

  LoginUsecase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(LoginParams params) async {
    return await repository.login(params.email, params.password);
  }
}
