import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';

class TiltSensorService {
  StreamSubscription<AccelerometerEvent>? _subscription;

  bool get isSupported {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  void listen({
    required Function(double x, double y, double z) onAccelerometerData,
    Function(Object)? onError,
  }) {
    // Si no es un entorno móvil soportado, no hacemos nada (No-Op)
    if (!isSupported) return;

    try {
      _subscription = accelerometerEventStream().listen(
        (AccelerometerEvent event) {
          onAccelerometerData(event.x, event.y, event.z);
        },
        onError: onError,
      );
    } catch (e) {
      debugPrint('Excepción al escuchar acelerómetro en platforma no soportada: $e');
      if (onError != null) onError(e);
    }
  }

  void dispose() {
    _subscription?.cancel();
    _subscription = null;
  }
}