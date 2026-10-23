import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import 'package:npi/data/repositories/location_repository.dart';

enum ProximityState { inside, near, far }

// auto lets the GPS decide the mode
enum DisplayMode { auto, forcedInside, forcedNear, forcedFar }

class OrientationViewModel extends ChangeNotifier {
  ProximityState _proximityState = ProximityState.inside;
  ProximityState get proximityState => _proximityState;

  DisplayMode _displayMode = DisplayMode.auto;
  DisplayMode get displayMode => _displayMode;

  // Thresholds for view selection
  static const double _insideThreshold = 180; // Below this meters, inside mode
  static const double _nearThreshold = 1500; // Below this meters, near mode

  void evaluateLocation(double distanceMeters) {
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
