import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:workmanager/workmanager.dart';
import 'package:call_recording/core/di/injection_container.dart' as di;
import 'package:call_recording/core/network/sync_manager.dart';
import 'package:call_recording/data/models/call_log_model.dart';
import 'package:call_recording/data/models/location_model.dart';
import 'package:call_recording/presentation/providers/auth_provider.dart';
import 'package:call_recording/presentation/providers/monitoring_provider.dart';
import 'package:call_recording/presentation/screens/auth/login_screen.dart';
import 'package:call_recording/presentation/screens/consent/consent_screen.dart';
import 'package:call_recording/presentation/screens/dashboard/dashboard_screen.dart';
import 'package:call_recording/presentation/screens/splash/splash_screen.dart';
import 'package:call_recording/presentation/screens/settings/settings_screen.dart';
import 'package:call_recording/presentation/screens/location/location_history_screen.dart';
import 'package:call_recording/presentation/screens/logs/call_logs_screen.dart';

const syncTaskName = "com.example.call_recording.syncTask";

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    await Hive.initFlutter();
    Hive.registerAdapter(CallLogModelAdapter());
    Hive.registerAdapter(LocationModelAdapter());

    await di.init();
    
    final syncManager = di.sl<SyncManager>();
    await syncManager.syncData();
    
    return Future.value(true);
  });
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  await Hive.initFlutter();
  Hive.registerAdapter(CallLogModelAdapter());
  Hive.registerAdapter(LocationModelAdapter());
  await di.init();
  await Workmanager().initialize(callbackDispatcher, isInDebugMode: false);
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => di.sl<AuthProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<MonitoringProvider>()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(393, 852),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          title: 'Enterprise Monitor',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E4B9F)),
            useMaterial3: true,
            fontFamily: 'Inter',
          ),
          initialRoute: '/',
          routes: {
            '/': (context) => const SplashScreen(),
            '/login': (context) => const LoginScreen(),
            '/consent': (context) => const ConsentScreen(),
            '/dashboard': (context) => const DashboardScreen(),
            '/settings': (context) => const SettingsScreen(),
            '/location_history': (context) => const LocationHistoryScreen(),
            '/call_logs': (context) => const CallLogsScreen(),
          },
        );
      },
    );
  }
}
