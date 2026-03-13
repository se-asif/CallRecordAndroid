import 'package:dartz/dartz.dart';
import 'package:call_recording/core/error/failures.dart';
import 'package:call_recording/domain/entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> login(String email, String password);
  Future<String?> getToken();
  Future<int?> getUserId();
  Future<void> logout();
}
