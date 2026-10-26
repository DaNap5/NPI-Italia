import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:npi/data/repositories/location_repository.dart';

enum ProximityState { inside, near, far }

enum OrientationStatus { idle, loading, success, unavailable, error }

// auto lets the GPS decide the mode
enum DisplayMode { auto, forcedInside, forcedNear, forcedFar }

class OrientationViewModel extends ChangeNotifier {
  OrientationViewModel(this._locationRepository);

  final LocationRepository _locationRepository;

  OrientationStatus _status = OrientationStatus.idle;
  OrientationStatus get status => _status;

  double? _distanceMeters;
  double? get distanceMeters => _distanceMeters;

  ProximityState _proximityState = ProximityState.inside;
  ProximityState get proximityState => _proximityState;

  DisplayMode _displayMode = DisplayMode.auto;
  DisplayMode get displayMode => _displayMode;

  // Thresholds for view selection
  static const double _insideThreshold = 180; // Below this meters, inside mode
  static const double _nearThreshold = 1500; // Below this meters, near mode

  Future<void> refreshDistance() async {
    _status = OrientationStatus.loading;
    _distanceMeters = null;
    notifyListeners();

    try {
      final LatLng? currentLocation = await _locationRepository
          .getCurrentLocation();

      if (currentLocation == null) {
        _status = OrientationStatus.unavailable;
        notifyListeners();
        return;
      }

      _distanceMeters = _locationRepository.distanceToEtsiitMeters(
        currentLocation,
      );
      updateProximityFromDistance(_distanceMeters!);
      _status = OrientationStatus.success;
      notifyListeners();
    } catch (_) {
      _distanceMeters = null;
      _status = OrientationStatus.error;
      notifyListeners();
    }
  }

  void updateProximityFromDistance(double distanceMeters) {
    if (distanceMeters <= _insideThreshold) {
      _proximityState = ProximityState.inside;
    } else if (distanceMeters <= _nearThreshold) {
      _proximityState = ProximityState.near;
    } else {
      _proximityState = ProximityState.far;
    }
    notifyListeners();
  }

  // Alternates manually between "inside" and "far"
  void toggleManualMode() {
    final currentState = _displayMode == DisplayMode.auto
        ? _proximityState
        : (_displayMode == DisplayMode.forcedInside
              ? ProximityState.inside
              : (_displayMode == DisplayMode.forcedNear
                    ? ProximityState.near
                    : ProximityState.far));

    if (currentState == ProximityState.inside) {
      _displayMode = DisplayMode.forcedFar;
    } else {
      _displayMode = DisplayMode.forcedInside;
    }

    notifyListeners();
  }

  void resetToAuto() {
    _displayMode = DisplayMode.auto;
    notifyListeners();
  }

  // Determines what to show on the view
  ProximityState get currentDisplayState {
    if (_displayMode == DisplayMode.forcedInside) return ProximityState.inside;
    if (_displayMode == DisplayMode.forcedNear) return ProximityState.near;
    if (_displayMode == DisplayMode.forcedFar) return ProximityState.far;

    return _proximityState;
  }
}
