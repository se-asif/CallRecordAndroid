import 'package:dartz/dartz.dart';
import 'package:call_recording/core/error/exceptions.dart';
import 'package:call_recording/core/error/failures.dart';
import 'package:call_recording/data/datasources/local/auth_local_datasource.dart';
import 'package:call_recording/data/datasources/remote/auth_remote_datasource.dart';
import 'package:call_recording/domain/entities/user_entity.dart';
import 'package:call_recording/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, UserEntity>> login(String email, String password) async {
    try {
      final userModel = await remoteDataSource.login(email, password);
      
      // Save data locally on success
      await localDataSource.saveToken(userModel.token);
      await localDataSource.saveUserId(userModel.userId);
      
      return Right(userModel);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<String?> getToken() {
    return localDataSource.getToken();
  }

  @override
  Future<int?> getUserId() {
    return localDataSource.getUserId();
  }

  @override
  Future<void> logout() {
    return localDataSource.clearAuthData();
  }
}
