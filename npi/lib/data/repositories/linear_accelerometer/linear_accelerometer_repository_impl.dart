import 'package:npi/data/repositories/linear_accelerometer/linear_accelerometer_repository.dart';
import 'package:npi/data/services/linear_accelerometer_service.dart';

class LinearAccelerometerRepositoryImpl
    implements LinearAccelerometerRepository {
  LinearAccelerometerRepositoryImpl({
    LinearAccelerometerService? service,
  }) : _service = service ?? LinearAccelerometerService();

  final LinearAccelerometerService _service;

  @override
  bool get isSupported => _service.isSupported;

  @override
  void startListening({
    required Function(double accelerationZ) onAcceleration,
    Function(Object)? onError,
  }) {
    if (!isSupported) return;

    _service.listen(
      onData: (x, y, z) {
        onAcceleration(z);
      },
      onError: onError,
    );
  }

  @override
  void stopListening() {
    _service.dispose();
  }
}