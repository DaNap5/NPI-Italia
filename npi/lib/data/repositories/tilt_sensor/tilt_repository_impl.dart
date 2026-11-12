import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'tilt_repository.dart';

class TiltRepositoryImpl implements TiltRepository {
  StreamSubscription<AccelerometerEvent>? _accelSub;
  StreamSubscription<GyroscopeEvent>? _gyroSub;

  // Variables primitivas mutables para evitar GC (Garbage Collection) en cada tick
  double _lastGx = 0.0;
  double _lastGy = 0.0;
  double _lastGz = 0.0;

  @override
  bool get isSupported => true;

  @override
  void startListening({
    required void Function(
      double ax,
      double ay,
      double az,
      double gx,
      double gy,
      double gz,
    ) onSensorUpdate,
    Duration samplingPeriod = const Duration(milliseconds: 12),
  }) {
    stopListening();

    // El giroscopio solo actualiza los valores primitivos en memoria (costo CPU ~0)
    _gyroSub = gyroscopeEventStream(samplingPeriod: samplingPeriod).listen(
      (GyroscopeEvent event) {
        _lastGx = event.x;
        _lastGy = event.y;
        _lastGz = event.z;
      },
      onError: (_) {},
      cancelOnError: true,
    );

    // El acelerómetro actúa como reloj maestro a 60Hz exactos
    _accelSub = accelerometerEventStream(samplingPeriod: samplingPeriod).listen(
      (AccelerometerEvent event) {
        onSensorUpdate(
          event.x,
          event.y,
          event.z,
          _lastGx,
          _lastGy,
          _lastGz,
        );
      },
      onError: (error) {
        debugPrint('Error en acelerómetro: $error');
      },
      cancelOnError: true,
    );
  }

  @override
  void stopListening() {
    _accelSub?.cancel();
    _accelSub = null;
    _gyroSub?.cancel();
    _gyroSub = null;
  }
}