import 'package:hive/hive.dart';
import 'package:call_recording/data/models/call_log_model.dart';

abstract class CallLogLocalDataSource {
  Future<void> saveCallLog(CallLogModel callLog);
  Future<List<CallLogModel>> getPendingCallLogs();
  Future<void> markAsSynced(String id);
  Future<List<CallLogModel>> getAllCallLogs();
  Future<CallLogModel?> getCallLogByCallId(String callId);
}

class CallLogLocalDataSourceImpl implements CallLogLocalDataSource {
  static const String boxName = 'callLogBox';

  Future<Box<CallLogModel>> _getBox() async {
    return await Hive.openBox<CallLogModel>(boxName);
  }

  @override
  Future<void> saveCallLog(CallLogModel callLog) async {
    final box = await _getBox();
    await box.put(callLog.id, callLog);
  }

  @override
  Future<List<CallLogModel>> getPendingCallLogs() async {
    final box = await _getBox();
    return box.values.where((log) => log.syncStatus == 0).toList();
  }

  @override
  Future<void> markAsSynced(String id) async {
    final box = await _getBox();
    final log = box.get(id);
    if (log != null) {
      final updatedLog = CallLogModel(
        id: log.id,
        userId: log.userId,
        phoneNumber: log.phoneNumber,
        type: log.type,
        duration: log.duration,
        timestamp: log.timestamp,
        recordingPath: log.recordingPath,
        syncStatus: 1,
      );
      await box.put(id, updatedLog);
    }
  }

  @override
  Future<List<CallLogModel>> getAllCallLogs() async {
    final box = await _getBox();
    return box.values.toList();
  }

  @override
  Future<CallLogModel?> getCallLogByCallId(String callId) async {
    final box = await _getBox();
    return box.values.cast<CallLogModel?>().firstWhere(
      (log) => log?.callId == callId,
      orElse: () => null,
    );
  }
}
