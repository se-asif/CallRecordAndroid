import 'package:call_recording/core/permissions/permission_manager.dart';
import 'package:call_recording/data/datasources/local/call_log_local_datasource.dart';
import 'package:call_recording/data/datasources/local/location_local_datasource.dart';
import 'package:call_recording/data/models/call_log_model.dart';
import 'package:call_recording/data/models/location_model.dart';
import 'package:call_recording/core/di/injection_container.dart';
import 'package:flutter/cupertino.dart';

import '../../core/services/call_monitor_service.dart';
import '../../core/services/location_service.dart';

class MonitoringProvider extends ChangeNotifier {
  CallMonitorService? get _callMonitor => sl.isRegistered<CallMonitorService>() ? sl<CallMonitorService>() : null;
  LocationService? get _locationService => sl.isRegistered<LocationService>() ? sl<LocationService>() : null;

  bool _isMonitoring = false;
  bool _isAccessibilityEnabled = false;
  
  List<CallLogModel> _recentLogs = [];
  List<LocationModel> _recentLocations = [];
  
  int _callCount = 0;
  int _locationCount = 0;
  int _clipCount = 0;

  MonitoringProvider() {
    _setupCallbacks();
    refreshData();
  }

  void _setupCallbacks() {
    _callMonitor?.onUpdate = () => refreshData();
    _locationService?.onUpdate = () => refreshData();
  }

  bool get isMonitoring => _isMonitoring;
  bool get isAccessibilityEnabled => _isAccessibilityEnabled;
  List<CallLogModel> get recentLogs => _recentLogs;
  List<LocationModel> get recentLocations => _recentLocations;
  int get callCount => _callCount;
  int get locationCount => _locationCount;
  int get clipCount => _clipCount;

  Future<void> refreshData() async {
    final logDataSource = sl<CallLogLocalDataSource>();
    final locDataSource = sl<LocationLocalDataSource>();
    
    debugPrint('MonitoringProvider: Refreshing data...');
    
    // Ensure callbacks are set if services were registered late
    _setupCallbacks();
    
    _recentLogs = await logDataSource.getAllCallLogs();
    _recentLogs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    
    _recentLocations = await locDataSource.getAllLocations();
    
    _callCount = _recentLogs.length;
    _locationCount = _recentLocations.length;
    _clipCount = _recentLogs.where((l) => l.recordingPath != null).length;
    
    debugPrint('MonitoringProvider: Refresh complete. Logs: $_callCount, Locations: $_locationCount, Clips: $_clipCount');
    
    notifyListeners();
  }

  Future<void> checkAccessibility() async {
    _isAccessibilityEnabled = await _callMonitor?.isAccessibilityEnabled() ?? false;
    notifyListeners();
  }

  Future<void> openAccessibilitySettings() async {
    await _callMonitor?.openAccessibilitySettings();
  }

  Future<void> startMonitoring() async {
    if (_isMonitoring) return;
    
    // Check if essential permissions are granted
    final isGranted = await PermissionManager.checkAllGranted();
    if (!isGranted) {
      // We could potentially trigger a notification or snackbar here if we had context
      // but the provider should primarily handle state. The UI will check this too.
      return;
    }

    // Ensure callbacks are set when we start
    _setupCallbacks();
    
    try {
      await _callMonitor?.startForegroundService();
      // await _locationService?.startTracking(); // Disabled continuous tracking
      
      _isMonitoring = true;
      notifyListeners();
      refreshData();
    } catch (e) {
      // Log error or handle failure
    }
  }

  Future<void> stopMonitoring() async {
    if (!_isMonitoring) return;
    
    await _callMonitor?.stopForegroundService();
    await _locationService?.stopTracking();
    
    _isMonitoring = false;
    notifyListeners();
    refreshData();
  }

}
