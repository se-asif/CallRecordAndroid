import 'package:flutter/material.dart';
import 'package:call_recording/domain/entities/user_entity.dart';
import 'package:call_recording/domain/usecases/login_usecase.dart';
import 'package:call_recording/domain/repositories/auth_repository.dart';
import 'package:call_recording/core/di/injection_container.dart' as di;

class AuthProvider extends ChangeNotifier {
  final LoginUsecase loginUsecase;
  final AuthRepository authRepository;

  UserEntity? _user;
  bool _isLoading = false;
  String? _error;

  AuthProvider({
    required this.loginUsecase,
    required this.authRepository,
  });

  UserEntity? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await loginUsecase(LoginParams(email: email, password: password));

    return result.fold(
      (failure) {
        _isLoading = false;
        _error = failure.message;
        notifyListeners();
        return false;
      },
      (user) {
        _user = user;
        di.registerMonitoringServices(user.userId);
        _isLoading = false;
        notifyListeners();
        return true;
      },
    );
  }

  Future<void> checkAuthStatus() async {
    final token = await authRepository.getToken();
    final userId = await authRepository.getUserId();
    
    if (token != null && userId != null) {
      // In a real app, we might fetch user profile here
      _user = UserEntity(
        userId: userId,
        token: token,
        email: 'test@test.com', // Placeholder
      );
      di.registerMonitoringServices(userId);
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await authRepository.logout();
    _user = null;
    notifyListeners();
  }
}
