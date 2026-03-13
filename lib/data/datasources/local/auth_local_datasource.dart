import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class AuthLocalDataSource {
  Future<void> saveToken(String token);
  Future<void> saveUserId(int userId);
  Future<String?> getToken();
  Future<int?> getUserId();
  Future<void> clearAuthData();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final FlutterSecureStorage secureStorage;

  AuthLocalDataSourceImpl({required this.secureStorage});

  @override
  Future<void> saveToken(String token) async {
    await secureStorage.write(key: 'jwt_token', value: token);
  }

  @override
  Future<void> saveUserId(int userId) async {
    await secureStorage.write(key: 'user_id', value: userId.toString());
  }

  @override
  Future<String?> getToken() async {
    return await secureStorage.read(key: 'jwt_token');
  }

  @override
  Future<int?> getUserId() async {
    final userIdStr = await secureStorage.read(key: 'user_id');
    return userIdStr != null ? int.tryParse(userIdStr) : null;
  }

  @override
  Future<void> clearAuthData() async {
    await secureStorage.delete(key: 'jwt_token');
    await secureStorage.delete(key: 'user_id');
  }
}
