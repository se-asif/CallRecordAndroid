import 'package:flutter/services.dart';
import 'package:call_recording/core/services/contact_service.dart';
import 'package:call_recording/core/services/location_service.dart';
import 'package:call_recording/data/datasources/local/call_log_local_datasource.dart';
import 'package:call_recording/data/models/call_log_model.dart';
import 'package:logger/logger.dart';

class CallMonitorService {
  static const _channel = MethodChannel('com.example.call_recording/monitor');
  final CallLogLocalDataSource localDataSource;
  final ContactService contactService;
  final LocationService locationService;
  final Logger _logger = Logger();
  final int userId;
  VoidCallback? onUpdate;

  // Track the current call session to ensure location is only captured once
  // and recording duration is maximized.
  String? _currentCallId;
  String? _currentRecordingPath;
  int? _callStartTime;

  CallMonitorService({
    required this.localDataSource,
    required this.contactService,
    required this.locationService,
    required this.userId,
  }) {
    init();
  }

  void init() {
    _channel.setMethodCallHandler(_handleMethodCall);
    _logger.i('CallMonitorService initialized for userId: $userId');
  }

  Future<void> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'onCallUpdate':
        final Map<dynamic, dynamic> data = call.arguments;
        await _processCallUpdate(data);
        break;
      case 'onRecordingUpdate':
        final Map<dynamic, dynamic> data = call.arguments;
        _logger.i('Recording Update from Native: $data');
        if (data['status'] == 'STARTED' || data['status'] == 'STOPPED') {
          _currentRecordingPath = data['path'];
          // If stopped, we might want to update the latest log immediately
          if (data['status'] == 'STOPPED' && _currentCallId != null) {
            await _updateRecordingPathForCurrentSession();
          }
        }
        break;
      default:
        _logger.w('Unknown method called from native: ${call.method}');
    }
  }

  Future<void> _updateRecordingPathForCurrentSession() async {
    if (_currentCallId == null || _currentRecordingPath == null) return;
    final existingLog = await localDataSource.getCallLogByCallId(_currentCallId!);
    if (existingLog != null) {
      final updatedLog = existingLog.copyWith(recordingPath: _currentRecordingPath);
      await localDataSource.saveCallLog(updatedLog);
      onUpdate?.call();
      _logger.i('Recording path updated for session $_currentCallId: $_currentRecordingPath');
    }
  }

  Future<void> _processCallUpdate(Map<dynamic, dynamic> data) async {
    final state = data['state'] as String;
    final number = data['number'] as String;
    final timestamp = data['timestamp'] as int;

    _logger.i('Call Update received in Flutter: $state for $number');

    bool isNewCall = state == 'RINGING' || (state.contains('OFFHOOK') && _currentCallId == null);
    
    final callId = _currentCallId ?? timestamp.toString();
    final existingLog = await localDataSource.getCallLogByCallId(callId);

    double? latitude = existingLog?.latitude;
    double? longitude = existingLog?.longitude;

    if (isNewCall || (latitude == null && longitude == null)) {
      if (isNewCall) {
        _currentCallId = timestamp.toString();
        _currentRecordingPath = null;
        _logger.i('New call session started: $_currentCallId');
      }
      
      try {
        final position = await locationService.getCurrentLocation();
        if (position != null) {
          latitude = position.latitude;
          longitude = position.longitude;
        }
      } catch (e) {
        _logger.e('Failed to capture location: $e');
      }
    }

    String finalNumber = number;
    if (finalNumber == 'Unknown' && existingLog != null) {
      finalNumber = existingLog.phoneNumber;
    }

    String? contactName = existingLog?.contactName;
    if (finalNumber != 'Unknown' && (contactName == null || contactName.isEmpty)) {
      contactName = await contactService.getContactName(finalNumber);
    }

    if (state.contains('OFFHOOK')) {
      _callStartTime ??= DateTime.now().millisecondsSinceEpoch;
      
      final callLog = CallLogModel(
        id: existingLog?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        userId: userId,
        phoneNumber: finalNumber,
        type: state,
        duration: existingLog?.duration ?? 0,
        timestamp: existingLog?.timestamp ?? timestamp,
        recordingPath: _currentRecordingPath ?? existingLog?.recordingPath,
        syncStatus: 0,
        contactName: contactName,
        callId: callId,
        latitude: latitude,
        longitude: longitude,
      );
      
      await localDataSource.saveCallLog(callLog);
      onUpdate?.call();
    } else if (state.contains('ENDED') || state == 'MISSED' || state == 'IDLE') {
      _logger.i('Ending call session: $state');
      
      final int duration = _callStartTime != null ? ((timestamp - _callStartTime!) ~/ 1000) : (existingLog?.duration ?? 0);

      final finalLog = CallLogModel(
        id: existingLog?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        userId: userId,
        phoneNumber: finalNumber,
        type: state,
        duration: duration, 
        timestamp: existingLog?.timestamp ?? timestamp,
        recordingPath: _currentRecordingPath ?? existingLog?.recordingPath,
        syncStatus: 0,
        contactName: contactName ?? existingLog?.contactName,
        callId: callId,
        latitude: latitude,
        longitude: longitude,
      );
      
      await localDataSource.saveCallLog(finalLog);
      _logger.i('Final call session saved: ${finalLog.callId} with duration: $duration');
      
      // Keep session ID and recording path briefly to allow onRecordingUpdate(STOPPED) to update it if it comes milleseconds later
      // But reset start time
      _callStartTime = null;
      
      // Reset session after a short delay to allow final recording update
      Future.delayed(const Duration(seconds: 2), () {
        if (_callStartTime == null) { // Ensure no new call started
           _currentCallId = null;
           _currentRecordingPath = null;
        }
      });

      onUpdate?.call();
    }
  }

  // Convenience methods to start/stop native service
  Future<void> startForegroundService() async {
    try {
      await _channel.invokeMethod('startMonitoringService');
    } catch (e) {
      _logger.e('Failed to start native service: $e');
    }
  }

  Future<void> stopForegroundService() async {
    try {
      await _channel.invokeMethod('stopMonitoringService');
    } catch (e) {
      _logger.e('Failed to stop native service: $e');
    }
  }

  Future<bool> isAccessibilityEnabled() async {
    try {
      return await _channel.invokeMethod('checkAccessibilityService');
    } catch (e) {
      return false;
    }
  }

  Future<void> openAccessibilitySettings() async {
    try {
      await _channel.invokeMethod('openAccessibilitySettings');
    } catch (e) {
      _logger.e('Failed to open settings: $e');
    }
  }
}
