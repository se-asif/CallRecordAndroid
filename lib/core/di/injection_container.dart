import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:logger/logger.dart';

// Core
import 'package:call_recording/core/network/dio_client.dart';
import 'package:call_recording/core/services/call_monitor_service.dart';
import 'package:call_recording/core/services/location_service.dart';
import 'package:call_recording/core/services/contact_service.dart';
import 'package:call_recording/core/network/sync_manager.dart';

// Data
import 'package:call_recording/data/datasources/remote/auth_remote_datasource.dart';
import 'package:call_recording/data/datasources/local/auth_local_datasource.dart';
import 'package:call_recording/data/datasources/local/call_log_local_datasource.dart';
import 'package:call_recording/data/datasources/local/location_local_datasource.dart';
import 'package:call_recording/data/repositories/auth_repository_impl.dart';
import 'package:call_recording/data/models/call_log_model.dart';
import 'package:call_recording/data/models/location_model.dart';

// Domain
import 'package:call_recording/domain/repositories/auth_repository.dart';
import 'package:call_recording/domain/usecases/login_usecase.dart';

// Presentation
import 'package:call_recording/presentation/providers/auth_provider.dart';
import 'package:call_recording/presentation/providers/monitoring_provider.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // External
  final logger = Logger();
  sl.registerLazySingleton(() => logger);
  
  final dio = Dio();
  sl.registerLazySingleton(() => dio);
  
  sl.registerLazySingleton(() => DioClient(dio: sl(), logger: sl()));
  
  const secureStorage = FlutterSecureStorage();
  sl.registerLazySingleton(() => secureStorage);

  // Data Sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(dio: sl<DioClient>().dio),
  );
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(secureStorage: sl()),
  );
  sl.registerLazySingleton<CallLogLocalDataSource>(
    () => CallLogLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<LocationLocalDataSource>(
    () => LocationLocalDataSourceImpl(),
  );

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );

  // Use Cases
  sl.registerLazySingleton(() => LoginUsecase(sl()));

  // Providers
  sl.registerFactory(
    () => AuthProvider(
      loginUsecase: sl(),
      authRepository: sl(),
    ),
  );
  
  sl.registerLazySingleton(
    () => MonitoringProvider(),
  );

  // Core Services (Will be registered dynamically or as Singletons)
  sl.registerLazySingleton(() => ContactService());
  
  sl.registerLazySingleton(() => SyncManager(
    dio: sl(),
    callLogLocalDataSource: sl(),
    locationLocalDataSource: sl(),
  ));
}

// Helper to register dynamic services after login
void registerMonitoringServices(int userId) {
  if (!sl.isRegistered<CallMonitorService>()) {
    sl.registerLazySingleton(() => CallMonitorService(
      localDataSource: sl(),
      contactService: sl(),
      locationService: sl(),
      userId: userId,
    ));
  }
  
  if (!sl.isRegistered<LocationService>()) {
    sl.registerLazySingleton(() => LocationService(
      localDataSource: sl(),
      userId: userId,
    ));
  }
}
