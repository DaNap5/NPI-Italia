import 'package:npi/domain/models/floor_motion.dart';

class ProcessFloorMotionUseCase {
  static const double _threshold = 2.5;

  FloorMotion execute(double accelerationZ) {
    if (accelerationZ > _threshold) {
      return FloorMotion.up;
    }

    if (accelerationZ < -_threshold) {
      return FloorMotion.down;
    }

    return FloorMotion.none;
  }
}