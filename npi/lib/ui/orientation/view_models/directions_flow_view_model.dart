import 'dart:async';

import 'package:flutter/material.dart';
import 'package:npi/data/repositories/location_repository.dart';
import 'package:npi/data/services/location_service.dart';
import 'package:npi/ui/orientation/models/waypoint.dart';

enum DirectionsStage {
  destinationArea,
  insideDestinations,
  outsideDestinations,
  entranceChoice,
  checkingLocation,
  locationUnavailable,
  farFromFaculty,
  suggestedOrigin,
  originMethod,
  qrOrigin,
  waypointGuide,
}

enum DirectionsDestination { facultyEntrance, auxiliaryBuilding }

enum DirectionsRoute { indoor, outdoor, combined }

class DirectionsFlowViewModel extends ChangeNotifier {
  DirectionsFlowViewModel({
    LocationRepository? locationRepository,
    DirectionsDestination? initialDestination,
  }) : _locationRepository =
           locationRepository ??
           LocationRepository(GeolocatorLocationService()),
       _destination = initialDestination;

  final LocationRepository _locationRepository;
  int _locationRequestId = 0;
  bool _disposed = false;
  static const indoorWaypoints = <Waypoint>[
    Waypoint(
      id: 'door_2_7',
      name: 'Puerta 2.7',
      image: 'assets/orientation/waypoints/indoor_door_2_7.jpg',
      latitude: 37.197386,
      longitude: -3.624223,
      floor: 2,
      gpsRadiusMeters: 20,
      sensorSnapshot: SensorSnapshot(
        accelerometer: (x: -0.1, y: 4.4, z: 8.9),
        gyroscope: (x: 0.0, y: 0.0, z: 0.0),
        orientation: (azimuth: 193.0, pitch: -26.6, roll: -0.6),
        magneticField: 46.6,
        ambientLight: 123.4,
      ),
      direction: Icons.arrow_left,
    ),
    Waypoint(
      id: 'between_2_7_faculty',
      name: 'Lugar entre el Aula 2.7 y puerta facultad',
      image: 'assets/orientation/waypoints/indoor_corridor_faculty.jpg',
      latitude: 37.197386,
      longitude: -3.624223,
      floor: 0,
      gpsRadiusMeters: 20,
      sensorSnapshot: SensorSnapshot(
        accelerometer: (x: 0.3, y: 6.9, z: 7.1),
        gyroscope: (x: -0.1, y: 0.0, z: 0.0),
        orientation: (azimuth: 281.9, pitch: -44.2, roll: 1.3),
        magneticField: 29.7,
        ambientLight: 40.6,
      ),
      direction: Icons.turn_left,
    ),
    Waypoint(
      id: 'faculty_door',
      name: 'Puerta facultad',
      image: 'assets/orientation/waypoints/indoor_faculty_door.jpg',
      latitude: 37.196972,
      longitude: -3.624286,
      gpsRadiusMeters: 20,
      sensorSnapshot: SensorSnapshot(
        accelerometer: (x: 0.8, y: 1.9, z: 11.4),
        gyroscope: (x: -0.1, y: 0.0, z: 0.1),
        orientation: (azimuth: 211.1, pitch: -16.9, roll: -3.0),
        magneticField: 35.5,
        ambientLight: 515.3,
      ),
      direction: Icons.turn_slight_right,
    ),
  ];
  static const outdoorWaypoints = <Waypoint>[
    Waypoint(
      id: 'faculty_door',
      name: 'Puerta facultad',
      image: 'assets/orientation/waypoints/outdoor_faculty_door.jpg',
      latitude: 37.196972,
      longitude: -3.624286,
      gpsRadiusMeters: 35,
      sensorSnapshot: SensorSnapshot(
        accelerometer: (x: 1.7, y: 7.1, z: 7.7),
        gyroscope: (x: 0.1, y: 0.0, z: -0.1),
        orientation: (azimuth: 225.5, pitch: -39.2, roll: 2.7),
        magneticField: 30.7,
        ambientLight: 463.5,
      ),
      direction: Icons.turn_slight_right,
    ),
    Waypoint(
      id: 'between_faculty_auxiliary',
      name: 'Lugar entre la puerta de la facultad y el edificio auxiliar',
      image: 'assets/orientation/waypoints/between_faculty_auxiliary.jpg',
      latitude: 37.197418,
      longitude: -3.626194,
      gpsRadiusMeters: 35,
      sensorSnapshot: SensorSnapshot(
        accelerometer: (x: 0.5, y: 4.9, z: 9.1),
        gyroscope: (x: -0.1, y: 0.3, z: 0.1),
        orientation: (azimuth: 282.3, pitch: -31.1, roll: 8.7),
        magneticField: 33.3,
        ambientLight: 3218.6,
      ),
      direction: Icons.arrow_forward,
    ),
    Waypoint(
      id: 'auxiliary_door',
      name: 'Puerta edificio Auxiliar',
      image: 'assets/orientation/waypoints/outdoor_auxiliary_door.jpg',
      latitude: 37.197788,
      longitude: -3.630030,
      gpsRadiusMeters: 35,
      sensorSnapshot: SensorSnapshot(
        accelerometer: (x: 0.4, y: 4.5, z: 10.6),
        gyroscope: (x: 0.1, y: -0.3, z: -0.1),
        orientation: (azimuth: 139.9, pitch: -32.7, roll: -3.8),
        magneticField: 40.0,
        ambientLight: 980.5,
      ),
      direction: Icons.turn_slight_right,
    ),
  ];

  DirectionsStage _stage = DirectionsStage.destinationArea;
  DirectionsDestination? _destination;
  DirectionsRoute? _route;
  int _waypointIndex = 0;
  final List<DirectionsStage> _history = [];
  Timer? _waypointTimer;
  int _waypointRequestId = 0;
  bool _waypointRequestInFlight = false;
  double? _waypointDistanceMeters;
  bool _waypointReached = false;
  bool _waypointLocationUnavailable = false;
  final Set<int> _promptedWaypointIndices = {};
  int? _pendingArrivalWaypointIndex;

  DirectionsStage get stage => _stage;
  DirectionsDestination? get destination => _destination;
  DirectionsRoute? get route => _route;
  int get waypointIndex => _waypointIndex;
  double? get waypointDistanceMeters => _waypointDistanceMeters;
  bool get waypointReached => _waypointReached;
  bool get waypointLocationUnavailable => _waypointLocationUnavailable;
  int? get pendingArrivalWaypointIndex => _pendingArrivalWaypointIndex;
  List<Waypoint> get waypoints => switch (_route) {
    DirectionsRoute.indoor => indoorWaypoints,
    DirectionsRoute.outdoor => outdoorWaypoints,
    DirectionsRoute.combined => [
      ...indoorWaypoints,
      ...outdoorWaypoints.skip(1),
    ],
    null => const [],
  };
  bool get canGoBack => _history.isNotEmpty;

  bool get _usesAutomaticWaypointValidation =>
      _route == DirectionsRoute.outdoor ||
      (_route == DirectionsRoute.combined &&
          _waypointIndex >= indoorWaypoints.length);

  int get _trackedWaypointIndex {
    if (_waypointIndex < waypoints.length - 1) return _waypointIndex + 1;
    return _waypointIndex;
  }

  String? get trackedWaypointName =>
      _usesAutomaticWaypointValidation && waypoints.isNotEmpty
      ? waypoints[_trackedWaypointIndex].name
      : null;

  void chooseDestinationArea({required bool inside}) {
    _destination = null;
    _advance(
      inside
          ? DirectionsStage.insideDestinations
          : DirectionsStage.outsideDestinations,
    );
  }

  void chooseFacultyEntrance() {
    _destination = DirectionsDestination.facultyEntrance;
  }

  void chooseAuxiliaryBuilding() {
    _destination = DirectionsDestination.auxiliaryBuilding;
    _advance(DirectionsStage.entranceChoice);
  }

  Future<void> checkLocation() async {
    if (_destination == null || _stage == DirectionsStage.checkingLocation) {
      return;
    }
    final requestId = ++_locationRequestId;
    _advance(DirectionsStage.checkingLocation);
    final proximity = await _locationRepository.checkFacultyProximity();
    if (_disposed ||
        requestId != _locationRequestId ||
        _stage != DirectionsStage.checkingLocation) {
      return;
    }
    _advance(switch (proximity) {
      FacultyProximity.near => DirectionsStage.suggestedOrigin,
      FacultyProximity.far => DirectionsStage.farFromFaculty,
      FacultyProximity.unavailable => DirectionsStage.locationUnavailable,
    });
  }

  void chooseManualLocation({required bool near}) {
    _advance(
      near ? DirectionsStage.suggestedOrigin : DirectionsStage.farFromFaculty,
    );
  }

  void chooseOriginMethod() => _advance(DirectionsStage.originMethod);

  void chooseQrOrigin() => _advance(DirectionsStage.qrOrigin);

  void startGuideFromClassroom() {
    final route = switch (_destination) {
      DirectionsDestination.facultyEntrance => DirectionsRoute.indoor,
      DirectionsDestination.auxiliaryBuilding => DirectionsRoute.combined,
      null => null,
    };
    if (route == null) return;
    _startGuide(route);
  }

  void startGuideFromEntrance() {
    if (_destination != DirectionsDestination.auxiliaryBuilding) return;
    _startGuide(DirectionsRoute.outdoor);
  }

  void nextWaypoint() {
    if (_stage != DirectionsStage.waypointGuide ||
        _waypointIndex >= waypoints.length - 1) {
      return;
    }
    _waypointIndex++;
    _startWaypointTracking();
    notifyListeners();
  }

  void previousWaypoint() {
    if (_stage != DirectionsStage.waypointGuide || _waypointIndex == 0) return;
    _waypointIndex--;
    _startWaypointTracking();
    notifyListeners();
  }

  int? takePendingArrivalPrompt() {
    final target = _pendingArrivalWaypointIndex;
    _pendingArrivalWaypointIndex = null;
    return target;
  }

  bool confirmArrival(int targetWaypointIndex) {
    if (_stage != DirectionsStage.waypointGuide ||
        !_usesAutomaticWaypointValidation ||
        _trackedWaypointIndex != targetWaypointIndex) {
      return false;
    }
    if (_waypointIndex == waypoints.length - 1) return true;
    nextWaypoint();
    return false;
  }

  void goBack() {
    if (_history.isEmpty) return;
    if (_stage == DirectionsStage.checkingLocation) _locationRequestId++;
    if (_stage == DirectionsStage.waypointGuide) {
      _waypointTimer?.cancel();
      _waypointRequestId++;
      _pendingArrivalWaypointIndex = null;
      _route = null;
      _waypointIndex = 0;
    }
    _stage = _history.removeLast();
    if (_stage == DirectionsStage.checkingLocation && _history.isNotEmpty) {
      _locationRequestId++;
      _stage = _history.removeLast();
    }
    if (_stage == DirectionsStage.destinationArea) _destination = null;
    notifyListeners();
  }

  void _startGuide(DirectionsRoute route) {
    _route = route;
    _waypointIndex = 0;
    _promptedWaypointIndices.clear();
    _pendingArrivalWaypointIndex = null;
    _advance(DirectionsStage.waypointGuide);
    _startWaypointTracking();
  }

  void _startWaypointTracking() {
    _waypointTimer?.cancel();
    _waypointTimer = null;
    _waypointRequestId++;
    _waypointRequestInFlight = false;
    _pendingArrivalWaypointIndex = null;
    _waypointDistanceMeters = null;
    _waypointReached = false;
    _waypointLocationUnavailable = false;
    if (!_usesAutomaticWaypointValidation) {
      notifyListeners();
      return;
    }
    _checkWaypointLocation();
    _waypointTimer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => _checkWaypointLocation(),
    );
  }

  Future<void> _checkWaypointLocation() async {
    if (_disposed ||
        _stage != DirectionsStage.waypointGuide ||
        !_usesAutomaticWaypointValidation ||
        _waypointRequestInFlight) {
      return;
    }
    final requestId = ++_waypointRequestId;
    _waypointRequestInFlight = true;
    WaypointProximity result;
    try {
      result = await _locationRepository.checkWaypointProximity(
        waypoints[_trackedWaypointIndex],
      );
    } catch (_) {
      result = const WaypointProximity.unavailable();
    }
    if (requestId == _waypointRequestId) _waypointRequestInFlight = false;
    if (_disposed ||
        requestId != _waypointRequestId ||
        _stage != DirectionsStage.waypointGuide) {
      return;
    }
    _waypointDistanceMeters = result.distanceMeters;
    _waypointReached = result.reached;
    _waypointLocationUnavailable = !result.isAvailable;
    if (result.reached &&
        _promptedWaypointIndices.add(_trackedWaypointIndex)) {
      _pendingArrivalWaypointIndex = _trackedWaypointIndex;
    }
    notifyListeners();
  }

  void _advance(DirectionsStage next) {
    _history.add(_stage);
    _stage = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _locationRequestId++;
    _waypointRequestId++;
    _waypointTimer?.cancel();
    super.dispose();
  }
}
