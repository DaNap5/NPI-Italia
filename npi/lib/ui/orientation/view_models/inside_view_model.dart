import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:npi/data/repositories/gyroscope/gyroscope_repository.dart';
import 'package:npi/data/repositories/linear_accelerometer/linear_accelerometer_repository.dart';
import 'package:npi/domain/models/floor_motion.dart';
import 'package:npi/domain/use_cases/inside_view_motion_use_case/process_floor_motion_use_case.dart';

class InsideViewModel extends ChangeNotifier {
  InsideViewModel({
    required LinearAccelerometerRepository repository,
    required GyroscopeRepository gyroscopeRepository,
    required ProcessFloorMotionUseCase processFloorMotion,
    int initialFloorIndex = 1,
  })  : _accelerometerRepository = repository,
        _gyroscopeRepository = gyroscopeRepository,
        _processFloorMotion = processFloorMotion,
        _floorIndex = initialFloorIndex.clamp(0, 6) {
    _startListening();
  }

  final LinearAccelerometerRepository _accelerometerRepository;
  final GyroscopeRepository _gyroscopeRepository;
  final ProcessFloorMotionUseCase _processFloorMotion;

  int _floorIndex;
  int get floorIndex => _floorIndex;

  bool get isSupported =>
      _accelerometerRepository.isSupported && _gyroscopeRepository.isSupported;

  bool _isArmed = true;
  bool _disposed = false;

  double _lastAccelerationZ = 0.0;
  DateTime _lastAccelTime = DateTime.fromMillisecondsSinceEpoch(0);
  double _lastGyroX = 0.0;

  Timer? _rearmTimer;

  static const double _rearmAccelThreshold = 1.0;
  static const double _rearmGyroThreshold = 0.6;
  static const Duration _rearmDuration = Duration(milliseconds: 250);
  static const Duration _sensorSyncWindow = Duration(milliseconds: 120);

  void _startListening() {
    if (!isSupported) return;

    _accelerometerRepository.startListening(
      onAcceleration: (double accelerationZ) {
        _lastAccelerationZ = accelerationZ;
        _lastAccelTime = DateTime.now();
        _evaluateMovement();
      },
      onError: (error) {
        debugPrint('Error en acelerómetro lineal: $error');
      },
    );

    _gyroscopeRepository.startListening(
      onGyroscope: (double x, double y, double z) {
        _lastGyroX = x;
        _evaluateMovement();
      },
      onError: (error) {
        debugPrint('Error en giroscopio: $error');
      },
    );
  }

  void _evaluateMovement() {
    if (_disposed) return;

    final now = DateTime.now();
    // Si la lectura del acelerómetro es antigua (> 120 ms), la consideramos 0
    final double effectiveAccelZ =
        now.difference(_lastAccelTime) <= _sensorSyncWindow
            ? _lastAccelerationZ
            : 0.0;

    final motion = _processFloorMotion.execute(
      accelerationZ: effectiveAccelZ,
      gyroX: _lastGyroX,
    );

    if (motion == FloorMotion.none) {
      // Rearmamos solo cuando ambos sensores están en reposo
      final bool isResting = _lastAccelerationZ.abs() < _rearmAccelThreshold &&
          _lastGyroX.abs() < _rearmGyroThreshold;

      if (isResting) {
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
    _accelerometerRepository.stopListening();
    _gyroscopeRepository.stopListening();

    super.dispose();
  }
}