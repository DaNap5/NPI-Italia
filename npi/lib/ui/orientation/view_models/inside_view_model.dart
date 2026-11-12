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

  FloorMotionError _motionError = FloorMotionError.none;
  FloorMotionError get motionError => _motionError;

  bool get isSupported =>
      _accelerometerRepository.isSupported && _gyroscopeRepository.isSupported;

  bool _isArmed = true;
  bool _attemptInProgress = false;
  bool _disposed = false;

  double _lastAccelerationZ = 0.0;
  DateTime _lastAccelTime = DateTime.fromMillisecondsSinceEpoch(0);
  double _lastGyroX = 0.0;

  Timer? _rearmTimer;
  Timer? _errorClearTimer;

  static const double _attemptStartGyroThreshold = 1.3;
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
    final double effectiveAccelZ =
        now.difference(_lastAccelTime) <= _sensorSyncWindow
            ? _lastAccelerationZ
            : 0.0;

    final (motion, detectionError) = _processFloorMotion.execute(
      accelerationZ: effectiveAccelZ,
      gyroX: _lastGyroX,
    );

    // 1. Movimiento demasiado brusco: bloquea cambio de planta y avisa
    if (detectionError == FloorMotionError.excessiveMotion) {
      _rearmTimer?.cancel();
      _rearmTimer = null;

      if (_isArmed) {
        _isArmed = false;
        _attemptInProgress = false;
        _triggerError(FloorMotionError.excessiveMotion);
      }
      return;
    }

    // 2. Sin movimiento válido detectado todavía
    if (motion == FloorMotion.none) {
      if (_isArmed && _lastGyroX.abs() >= _attemptStartGyroThreshold) {
        _attemptInProgress = true;
      }

      final bool isResting = _lastAccelerationZ.abs() < _rearmAccelThreshold &&
          _lastGyroX.abs() < _rearmGyroThreshold;

      if (isResting) {
        if (_isArmed && _attemptInProgress) {
          _attemptInProgress = false;
          _triggerError(FloorMotionError.insufficientMotion);
        }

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

    // 3. Movimiento válido detectado
    _rearmTimer?.cancel();
    _rearmTimer = null;

    if (!_isArmed) return;

    _isArmed = false;
    _attemptInProgress = false;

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

    if (newIndex == _floorIndex) {
      _triggerError(
        direction > 0
            ? FloorMotionError.topFloorReached
            : FloorMotionError.bottomFloorReached,
      );
      return;
    }

    _clearError();
    _floorIndex = newIndex;
    notifyListeners();
  }

  void _triggerError(FloorMotionError error) {
    _errorClearTimer?.cancel();
    _motionError = error;
    notifyListeners();

    _errorClearTimer = Timer(const Duration(seconds: 2), _clearError);
  }

  void _clearError() {
    if (_motionError == FloorMotionError.none) return;
    _motionError = FloorMotionError.none;
    if (!_disposed) notifyListeners();
  }

  void setFloor(int index) {
    final newIndex = index.clamp(0, 6);
    if (newIndex == _floorIndex) return;

    _clearError();
    _floorIndex = newIndex;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _rearmTimer?.cancel();
    _errorClearTimer?.cancel();
    _accelerometerRepository.stopListening();
    _gyroscopeRepository.stopListening();
    super.dispose();
  }
}