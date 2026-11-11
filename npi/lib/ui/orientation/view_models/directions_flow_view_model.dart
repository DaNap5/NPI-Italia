import 'package:flutter/foundation.dart';
import 'package:npi/ui/orientation/models/waypoint.dart';

enum DirectionsStage {
  destinationArea,
  insideDestinations,
  outsideDestinations,
  entranceChoice,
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
  static const indoorWaypoints = <Waypoint>[
    Waypoint(
      id: 'door_2_7',
      name: 'Puerta 2.7',
      image: 'assets/orientation/PrimeraSola.jpg',
    ),
    Waypoint(
      id: 'between_2_7_faculty',
      name: 'Lugar entre el Aula 2.7 y puerta facultad',
      image: 'assets/orientation/SegundaSola.jpg',
      direction: Icons.arrow_forward,
    ),
    Waypoint(
      id: 'faculty_door',
      name: 'Puerta facultad',
      image: 'assets/orientation/TerceraSola.jpg',
      direction: Icons.arrow_right_alt,
    ),
  ];
  static const outdoorWaypoints = <Waypoint>[
    Waypoint(
      id: 'faculty_door',
      name: 'Puerta facultad',
      image: 'assets/orientation/Etsii.jpg',
    ),
    Waypoint(
      id: 'between_faculty_auxiliary',
      name: 'Lugar entre la puerta de la facultad y el edificio auxiliar',
      image: 'assets/orientation/CuartaSola.jpg',
      direction: Icons.arrow_forward,
    ),
    Waypoint(
      id: 'auxiliary_door',
      name: 'Puerta edificio Auxiliar',
      image: 'assets/orientation/QuintaSola.jpg',
      direction: Icons.arrow_right_alt,
    ),
  ];

  DirectionsStage _stage = DirectionsStage.destinationArea;
  DirectionsDestination? _destination;
  DirectionsRoute? _route;
  int _waypointIndex = 0;
  final List<DirectionsStage> _history = [];

  DirectionsStage get stage => _stage;
  DirectionsDestination? get destination => _destination;
  DirectionsRoute? get route => _route;
  int get waypointIndex => _waypointIndex;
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

  void resolveMockGpsPermission({required bool granted}) {
    _advance(
      granted
          ? DirectionsStage.suggestedOrigin
          : DirectionsStage.locationUnavailable,
    );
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
    notifyListeners();
  }

  void previousWaypoint() {
    if (_stage != DirectionsStage.waypointGuide || _waypointIndex == 0) return;
    _waypointIndex--;
    notifyListeners();
  }

  void goBack() {
    if (_history.isEmpty) return;
    if (_stage == DirectionsStage.waypointGuide) {
      _route = null;
      _waypointIndex = 0;
    }
    _stage = _history.removeLast();
    if (_stage == DirectionsStage.destinationArea) _destination = null;
    notifyListeners();
  }

  void _startGuide(DirectionsRoute route) {
    _route = route;
    _waypointIndex = 0;
    _advance(DirectionsStage.waypointGuide);
  }

  void _advance(DirectionsStage next) {
    _history.add(_stage);
    _stage = next;
    notifyListeners();
  }
}
