import 'package:npi/data/repositories/tilt_sensor/tilt_repository.dart';
import 'package:npi/data/services/tilt_sensor_service.dart';

class TiltRepositoryImpl implements TiltRepository {
  TiltRepositoryImpl({TiltSensorService? sensorService})
      : _sensorService = sensorService ?? TiltSensorService();

  final TiltSensorService _sensorService;

  static const double _tiltThresholdX = 4.5;
  static const double _minVerticalY = 7.5;

  @override
  bool get isSupported => _sensorService.isSupported;

  @override
  void startListening({
    required Function(double normalizedX, bool isVertical) onTiltUpdate,
    Function(Object)? onError,
  }) {
    // Si no está soportado, finaliza limpiamente sin hacer nada
    if (!isSupported) return;

    _sensorService.listen(
      onAccelerometerData: (x, y, z) {
        final bool isVertical = y > _minVerticalY;
        final double normalizedX = (-x / _tiltThresholdX).clamp(-1.0, 1.0);
        onTiltUpdate(normalizedX, isVertical);
      },
      onError: onError,
    );
  }

  @override
  void stopListening() {
    _sensorService.dispose();
  }
}