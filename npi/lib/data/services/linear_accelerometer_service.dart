import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';

class LinearAccelerometerService {
  StreamSubscription<UserAccelerometerEvent>? _subscription;

  bool get isSupported {
    if (kIsWeb) return false;

    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  void listen({
    required Function(double x, double y, double z) onData,
    Function(Object)? onError,
  }) {
    if (!isSupported) return;

    _subscription?.cancel();

    _subscription = userAccelerometerEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).listen(
      (event) {
        onData(event.x, event.y, event.z);
      },
      onError: onError,
    );
  }

  void dispose() {
    _subscription?.cancel();
    _subscription = null;
  }
}