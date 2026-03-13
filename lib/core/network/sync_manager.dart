import 'package:dio/dio.dart';
import 'package:call_recording/data/datasources/local/call_log_local_datasource.dart';
import 'package:call_recording/data/datasources/local/location_local_datasource.dart';
import 'package:logger/logger.dart';

class SyncManager {
  final Dio dio;
  final CallLogLocalDataSource callLogLocalDataSource;
  final LocationLocalDataSource locationLocalDataSource;
  final Logger _logger = Logger();

  SyncManager({
    required this.dio,
    required this.callLogLocalDataSource,
    required this.locationLocalDataSource,
  });

  Future<void> syncData() async {
    _logger.i('Starting data synchronization...');
    
    await _syncCallLogs();
    await _syncLocations();
    
    _logger.i('Synchronization completed.');
  }

  Future<void> _syncCallLogs() async {
    final pendingLogs = await callLogLocalDataSource.getPendingCallLogs();
    _logger.i('Syncing ${pendingLogs.length} call logs...');

    for (final log in pendingLogs) {
      try {
        // Simulate upload
        await dio.post('/calls', data: {
          'id': log.id,
          'userId': log.userId,
          'phoneNumber': log.phoneNumber,
          'type': log.type,
          'duration': log.duration,
          'timestamp': log.timestamp,
        });

        await callLogLocalDataSource.markAsSynced(log.id);
        _logger.i('Call log synced: ${log.id}');
      } catch (e) {
        _logger.e('Error syncing call log ${log.id}: $e');
      }
    }
  }

  Future<void> _syncLocations() async {
    final pendingLocations = await locationLocalDataSource.getPendingLocations();
    _logger.i('Syncing ${pendingLocations.length} locations...');

    for (final loc in pendingLocations) {
      try {
        await dio.post('/locations', data: {
          'id': loc.id,
          'userId': loc.userId,
          'latitude': loc.latitude,
          'longitude': loc.longitude,
          'timestamp': loc.timestamp,
        });

        await locationLocalDataSource.markAsSynced(loc.id!);
        _logger.i('Location synced: ${loc.id}');
      } catch (e) {
        _logger.e('Error syncing location ${loc.id}: $e');
      }
    }
  }
}
// Note: loc.id! is used assuming ID is always present or using indexed sync
