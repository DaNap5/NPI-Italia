import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:npi/data/services/location_service.dart';
import 'package:npi/ui/orientation/models/waypoint.dart';

enum FacultyProximity { near, far, unavailable }

class WaypointProximity {
  const WaypointProximity({
    required this.distanceMeters,
    required this.accuracyMeters,
    required this.reached,
  });

  const WaypointProximity.unavailable()
    : distanceMeters = null,
      accuracyMeters = null,
      reached = false;

  final double? distanceMeters;
  final double? accuracyMeters;
  final bool reached;

  bool get isAvailable => distanceMeters != null;
}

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

  Future<WaypointProximity> checkWaypointProximity(
    Waypoint waypoint,
  ) async {
    if (!waypoint.hasGpsCoordinates) {
      return const WaypointProximity.unavailable();
    }

    try {
      if (!await _service.isLocationEnabled()) {
        _debugLocation('waypoint unavailable: location is disabled');
        return const WaypointProximity.unavailable();
      }

      var permission = await _service.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await _service.requestPermission();
      }
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        _debugLocation('waypoint unavailable: permission is $permission');
        return const WaypointProximity.unavailable();
      }

      final position = await _service.getCurrentPosition();
      final distance = distanceBetweenMeters(
        position.latitude,
        position.longitude,
        waypoint.latitude!,
        waypoint.longitude!,
      );
      final accuracy = position.accuracy;
      final hasUsableAccuracy = position.hasAccuracy || accuracy > 0;
      if (!hasUsableAccuracy ||
          !distance.isFinite ||
          !accuracy.isFinite ||
          accuracy < 0) {
        _debugLocation('waypoint unavailable: invalid location fix');
        return const WaypointProximity.unavailable();
      }

      final reached = distance + accuracy <= waypoint.gpsRadiusMeters;
      _debugLocation(
        'waypoint=${waypoint.id}, distance=${distance.toStringAsFixed(1)}m, '
        'accuracy=${accuracy.toStringAsFixed(1)}m, reached=$reached',
      );
      return WaypointProximity(
        distanceMeters: distance,
        accuracyMeters: accuracy,
        reached: reached,
      );
    } catch (error) {
      _debugLocation(
        'waypoint unavailable: ${error.runtimeType}: $error',
      );
      return const WaypointProximity.unavailable();
    }
  }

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
