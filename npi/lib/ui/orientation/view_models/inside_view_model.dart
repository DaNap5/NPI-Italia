import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:npi/data/repositories/linear_accelerometer/linear_accelerometer_repository.dart';
import 'package:npi/domain/models/floor_motion.dart';
import 'package:npi/domain/use_cases/inside_view_motion_use_case/process_floor_motion_use_case.dart';

class InsideViewModel extends ChangeNotifier {
  InsideViewModel({
    required LinearAccelerometerRepository repository,
    required ProcessFloorMotionUseCase processFloorMotion,
    int initialFloorIndex = 1,
  })  : _repository = repository,
        _processFloorMotion = processFloorMotion,
        _floorIndex = initialFloorIndex.clamp(0, 6) {
    _startListening();
  }

  final LinearAccelerometerRepository _repository;
  final ProcessFloorMotionUseCase _processFloorMotion;

  int _floorIndex;
  int get floorIndex => _floorIndex;
  bool get isSupported => _repository.isSupported;

  bool _isArmed = true;
  bool _disposed = false;

  Timer? _rearmTimer;

  static const double _rearmThreshold = 1.0;

  static const Duration _rearmDuration =
      Duration(milliseconds: 250);

  void _startListening() {
    if (!_repository.isSupported) return;

    _repository.startListening(
      onAcceleration: _handleMovement,
      onError: (error) {
        debugPrint('Error en acelerómetro lineal: $error');
      },
    );
  }

  void _handleMovement(double accelerationZ) {
    if (_disposed) return;

    final motion = _processFloorMotion.execute(accelerationZ);

    if (motion == FloorMotion.none) {
      if (accelerationZ.abs() < _rearmThreshold) {
        _rearmTimer ??= Timer(_rearmDuration, () {
          _isArmed = true;
          _rearmTimer = null;
        });
      } else {
        _rearmTimer?.cancel();
        _rearmTimer = null;
      }

      return;
    }

    _rearmTimer?.cancel();
    _rearmTimer = null;

    if (!_isArmed) return;

    _isArmed = false;

    switch (motion) {
      case FloorMotion.up:
        _changeFloor(1);
        break;

      case FloorMotion.down:
        _changeFloor(-1);
        break;

      case FloorMotion.none:
        break;
    }
  }

  void _changeFloor(int direction) {
    final newIndex = (_floorIndex + direction).clamp(0, 6);

    if (newIndex == _floorIndex) return;

    _floorIndex = newIndex;
    notifyListeners();
  }

  void setFloor(int index) {
    final newIndex = index.clamp(0, 6);

    if (newIndex == _floorIndex) return;

    _floorIndex = newIndex;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;

    _rearmTimer?.cancel();
    _repository.stopListening();

    super.dispose();
  }
}