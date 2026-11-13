import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:npi/data/services/location_service.dart';

enum FacultyProximity { near, far, unavailable }

class LocationRepository {
  LocationRepository(this._service);

  final LocationService _service;

  static const facultyLatitude = 37.197067;
  static const facultyLongitude = -3.624149;
  static const nearThresholdMeters = 750.0;

  void _debugLocation(String message) {
    if (kDebugMode) debugPrint('[Location] $message');
  }

  double distanceBetweenMeters(
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) => _service.distanceBetweenMeters(
    startLatitude,
    startLongitude,
    endLatitude,
    endLongitude,
  );

  double distanceToEtsiitMeters(double latitude, double longitude) =>
      distanceBetweenMeters(
        latitude,
        longitude,
        facultyLatitude,
        facultyLongitude,
      );

  Future<FacultyProximity> checkFacultyProximity() async {
    try {
      if (!await _service.isLocationEnabled()) {
        _debugLocation('unavailable: device location is disabled');
        return FacultyProximity.unavailable;
      }
      var permission = await _service.checkPermission();
      _debugLocation('permission check: $permission');
      if (permission == LocationPermission.denied) {
        permission = await _service.requestPermission();
        _debugLocation('permission request: $permission');
      }
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        _debugLocation('unavailable: permission is $permission');
        return FacultyProximity.unavailable;
      }

      final position = await _service.getCurrentPosition();
      final distance = distanceToEtsiitMeters(
        position.latitude,
        position.longitude,
      );
      final accuracy = position.accuracy;
      _debugLocation(
        'distance=${distance.toStringAsFixed(1)}m, '
        'accuracy=${accuracy.toStringAsFixed(1)}m, '
        'hasAccuracy=${position.hasAccuracy}, '
        'threshold=${nearThresholdMeters.toStringAsFixed(0)}m',
      );
      // geolocator_android 4.x wraps Position without copying hasAccuracy.
      // A positive accuracy value still comes from the Android location fix.
      final hasUsableAccuracy = position.hasAccuracy || accuracy > 0;
      if (!hasUsableAccuracy ||
          !distance.isFinite ||
          !accuracy.isFinite ||
          accuracy < 0) {
        _debugLocation('unavailable: invalid or missing accuracy/distance');
        return FacultyProximity.unavailable;
      }
      if (distance + accuracy <= nearThresholdMeters) {
        _debugLocation('result: near');
        return FacultyProximity.near;
      }
      if (distance - accuracy > nearThresholdMeters) {
        _debugLocation('result: far');
        return FacultyProximity.far;
      }
      _debugLocation('unavailable: accuracy range crosses the threshold');
      return FacultyProximity.unavailable;
    } catch (error) {
      _debugLocation('unavailable: ${error.runtimeType}: $error');
      return FacultyProximity.unavailable;
    }
  }
}
