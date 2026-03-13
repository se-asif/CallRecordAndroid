import 'package:hive/hive.dart';
import 'package:call_recording/data/models/location_model.dart';

abstract class LocationLocalDataSource {
  Future<void> saveLocation(LocationModel location);
  Future<List<LocationModel>> getPendingLocations();
  Future<void> markAsSynced(String id);
  Future<List<LocationModel>> getAllLocations();
}

class LocationLocalDataSourceImpl implements LocationLocalDataSource {
  static const String boxName = 'locationBox';

  Future<Box<LocationModel>> _getBox() async {
    return await Hive.openBox<LocationModel>(boxName);
  }

  @override
  Future<void> saveLocation(LocationModel location) async {
    final box = await _getBox();
    await box.add(location);
  }

  @override
  Future<List<LocationModel>> getPendingLocations() async {
    final box = await _getBox();
    return box.values.where((loc) => loc.syncStatus == 0).toList();
  }

  @override
  Future<void> markAsSynced(String id) async {
    final box = await _getBox();
    // Using index or a proper ID handling
    final loc = box.values.firstWhere((l) => l.id == id);
    final updated = LocationModel(
      id: loc.id,
      userId: loc.userId,
      latitude: loc.latitude,
      longitude: loc.longitude,
      timestamp: loc.timestamp,
      syncStatus: 1,
    );
    // Find index and put
    final index = box.values.toList().indexOf(loc);
    await box.putAt(index, updated);
  }

  @override
  Future<List<LocationModel>> getAllLocations() async {
    final box = await _getBox();
    return box.values.toList();
  }
}
