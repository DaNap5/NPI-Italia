import 'package:npi/domain/models/floor_motion.dart';

class ProcessFloorMotionUseCase {
  // Rango válido del giroscopio (rad/s)
  static const double _gyroMinThreshold = 2.8;
  static const double _gyroMaxThreshold = 8.5;

  // Rango válido del acelerómetro lineal (m/s²)
  static const double _accelMinThreshold = 1.8;
  static const double _accelMaxThreshold = 14.0;

  (FloorMotion, FloorMotionError) execute({
    required double accelerationZ,
    required double gyroX,
  }) {
    // 1. Comprobar si el movimiento es excesivamente brusco (sacudida violenta)
    if (accelerationZ.abs() > _accelMaxThreshold ||
        gyroX.abs() > _gyroMaxThreshold) {
      return (FloorMotion.none, FloorMotionError.excessiveMotion);
    }

    // 2. Comprobar que alcanza el impulso lineal mínimo
    if (accelerationZ.abs() < _accelMinThreshold) {
      return (FloorMotion.none, FloorMotionError.none);
    }

    // 3. Flip hacia adelante dentro del rango válido -> BAJAR PLANTA
    if (gyroX < -_gyroMinThreshold) {
      return (FloorMotion.down, FloorMotionError.none);
    }

    // 4. Flip hacia atrás dentro del rango válido -> SUBIR PLANTA
    if (gyroX > _gyroMinThreshold) {
      return (FloorMotion.up, FloorMotionError.none);
    }

    return (FloorMotion.none, FloorMotionError.none);
  }
}