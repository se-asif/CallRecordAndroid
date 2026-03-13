import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:call_recording/data/datasources/local/location_local_datasource.dart';
import 'package:call_recording/data/models/location_model.dart';
import 'package:logger/logger.dart';

class LocationService {
  final LocationLocalDataSource localDataSource;
  final int userId;
  final Logger _logger = Logger();
  StreamSubscription<Position>? _locationSubscription;
  VoidCallback? onUpdate;

  LocationService({
    required this.localDataSource,
    required this.userId,
  });

  Future<void> startTracking() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _logger.e('Location services are disabled.');
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _logger.e('Location permissions are denied');
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _logger.e('Location permissions are permanently denied');
      return;
    }
    _logger.i('Location tracking started for userId: $userId');
    _listenToLocationUpdates();
  }

  void _listenToLocationUpdates() {
    _locationSubscription?.cancel();
    // Continuous background tracking is disabled as per requirement to only capture on call events
    /*
    _locationSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen((Position position) async {
      final location = LocationModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: userId,
        latitude: position.latitude,
        longitude: position.longitude,
        timestamp: DateTime.now().millisecondsSinceEpoch,
        syncStatus: 0,
      );

      await localDataSource.saveLocation(location);
      _logger.i('Location saved: ${position.latitude}, ${position.longitude}');
      onUpdate?.call();
    });
    */
  }

  Future<void> stopTracking() async {
    await _locationSubscription?.cancel();
    _locationSubscription = null;
    _logger.i('Location tracking stopped');
  }

  Future<Position?> getCurrentLocation() async {
    return await Geolocator.getCurrentPosition();
  }
}
