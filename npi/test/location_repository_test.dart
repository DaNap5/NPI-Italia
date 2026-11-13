import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:npi/data/repositories/location_repository.dart';
import 'package:npi/data/services/location_service.dart';
import 'package:npi/ui/orientation/view_models/directions_flow_view_model.dart';

class FakeLocationService implements LocationService {
  bool enabled = true;
  LocationPermission permission = LocationPermission.whileInUse;
  LocationPermission requestedPermission = LocationPermission.whileInUse;
  double distance = 0;
  double accuracy = 0;
  bool hasAccuracy = true;
  bool failPosition = false;
  bool timeOut = false;
  int requests = 0;
  int positions = 0;

  @override
  Future<bool> isLocationEnabled() async => enabled;

  @override
  Future<LocationPermission> checkPermission() async => permission;

  @override
  Future<LocationPermission> requestPermission() async {
    requests++;
    return requestedPermission;
  }

  @override
  Future<Position> getCurrentPosition() async {
    positions++;
    if (timeOut) throw TimeoutException('Position timed out');
    if (failPosition) throw Exception('Location unavailable');
    return Position(
      latitude: 37.197067,
      longitude: -3.624149,
      timestamp: DateTime.now(),
      accuracy: accuracy,
      hasAccuracy: hasAccuracy,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );
  }

  @override
  double distanceBetweenMeters(
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) => distance;
}

void main() {
  late FakeLocationService service;
  late LocationRepository repository;

  setUp(() {
    service = FakeLocationService();
    repository = LocationRepository(service);
  });

  test('reuses the coordinate distance operation for ETSIIT', () {
    service.distance = 123;
    expect(repository.distanceToEtsiitMeters(37.2, -3.6), 123);
    expect(repository.distanceBetweenMeters(1, 2, 3, 4), 123);
  });

  test('750 m is near when accuracy is zero', () async {
    service.distance = 750;
    expect(await repository.checkFacultyProximity(), FacultyProximity.near);
    expect(service.requests, 0);
  });

  test('a position unambiguously beyond 750 m is far', () async {
    service.distance = 800;
    service.accuracy = 20;
    expect(await repository.checkFacultyProximity(), FacultyProximity.far);
  });

  test('accuracy crossing the boundary requires manual location', () async {
    service.distance = 740;
    service.accuracy = 20;
    expect(
      await repository.checkFacultyProximity(),
      FacultyProximity.unavailable,
    );
    service.distance = 760;
    expect(
      await repository.checkFacultyProximity(),
      FacultyProximity.unavailable,
    );
  });

  test('missing accuracy requires manual location', () async {
    service.distance = 100;
    service.hasAccuracy = false;
    expect(
      await repository.checkFacultyProximity(),
      FacultyProximity.unavailable,
    );
  });

  test(
    'positive Android accuracy is usable when hasAccuracy is false',
    () async {
      service.distance = 3319.4;
      service.accuracy = 16.8;
      service.hasAccuracy = false;
      expect(await repository.checkFacultyProximity(), FacultyProximity.far);
    },
  );

  test('requests permission only when needed', () async {
    service.permission = LocationPermission.denied;
    service.requestedPermission = LocationPermission.whileInUse;
    expect(await repository.checkFacultyProximity(), FacultyProximity.near);
    expect(service.requests, 1);
    expect(service.positions, 1);
  });

  test(
    'denied permission and disabled service avoid position lookup',
    () async {
      service.permission = LocationPermission.denied;
      service.requestedPermission = LocationPermission.deniedForever;
      expect(
        await repository.checkFacultyProximity(),
        FacultyProximity.unavailable,
      );
      service.enabled = false;
      expect(
        await repository.checkFacultyProximity(),
        FacultyProximity.unavailable,
      );
      expect(service.positions, 0);
    },
  );

  test('position error requires manual location', () async {
    service.failPosition = true;
    expect(
      await repository.checkFacultyProximity(),
      FacultyProximity.unavailable,
    );
  });

  test('position timeout requires manual location', () async {
    service.timeOut = true;
    expect(
      await repository.checkFacultyProximity(),
      FacultyProximity.unavailable,
    );
  });

  test('outdoor waypoint uses measured distance at the 35 m boundary', () async {
    final waypoint = DirectionsFlowViewModel.outdoorWaypoints.first;
    expect(waypoint.gpsRadiusMeters, 35);
    service.accuracy = 40;
    service.distance = 35;
    expect((await repository.checkWaypointProximity(waypoint)).reached, isTrue);
    service.distance = 35.1;
    expect((await repository.checkWaypointProximity(waypoint)).reached, isFalse);
  });

  test('invalid waypoint location cannot report arrival', () async {
    final waypoint = DirectionsFlowViewModel.outdoorWaypoints.first;
    service.distance = 10;
    service.hasAccuracy = false;
    expect(
      (await repository.checkWaypointProximity(waypoint)).isAvailable,
      isFalse,
    );
  });
}
