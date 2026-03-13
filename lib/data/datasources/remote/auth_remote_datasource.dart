import 'package:dio/dio.dart';
import 'package:call_recording/data/models/user_model.dart';
import 'package:call_recording/core/error/exceptions.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login(String email, String password);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio dio;

  AuthRemoteDataSourceImpl({required this.dio});

  @override
  Future<UserModel> login(String email, String password) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    if (email == 'test@test.com' && password == '123456') {
      final response = {
        "token": "fake_jwt_token_123",
        "userId": 101,
      };
      return UserModel.fromJson(response, email);
    } else {
      throw ServerException('Invalid email or password');
    }
  }
}
