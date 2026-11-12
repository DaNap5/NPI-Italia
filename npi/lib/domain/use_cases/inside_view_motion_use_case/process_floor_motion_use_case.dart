import 'package:npi/domain/models/floor_motion.dart';

class ProcessFloorMotionUseCase {
  // Umbrales calibrables en dispositivo físico
  static const double _gyroFlipThreshold = 6;     // rad/s (rotación de muñeca)
  static const double _accelImpulseThreshold = 1.8; // m/s² (impulso lineal mínimo)

  FloorMotion execute({
    required double accelerationZ,
    required double gyroX,
  }) {
    // 1. Verificar que existe un impulso físico lineal (evita giros lentos o accidentales)
    if (accelerationZ.abs() < _accelImpulseThreshold) {
      return FloorMotion.none;
    }

    // 2. Flip hacia adelante (cabeceo negativo en eje X + impulso) -> SUBIR PLANTA
    if (gyroX < -_gyroFlipThreshold) {
      return FloorMotion.up;
    }

    // 3. Flip hacia atrás (cabeceo positivo en eje X + impulso) -> BAJAR PLANTA
    if (gyroX > _gyroFlipThreshold) {
      return FloorMotion.down;
    }

    return FloorMotion.none;
  }
}