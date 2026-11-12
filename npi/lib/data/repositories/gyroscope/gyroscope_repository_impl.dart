import 'package:npi/data/repositories/gyroscope/gyroscope_repository.dart';
import 'package:npi/data/services/gyroscope_service.dart';

class GyroscopeRepositoryImpl implements GyroscopeRepository {
  GyroscopeRepositoryImpl({
    GyroscopeService? service,
  }) : _service = service ?? GyroscopeService();

  final GyroscopeService _service;

  @override
  bool get isSupported => _service.isSupported;

  @override
  void startListening({
    required Function(double x, double y, double z) onGyroscope,
    Function(Object)? onError,
  }) {
    if (!isSupported) return;

    _service.listen(
      onData: onGyroscope,
      onError: onError,
    );
  }

  @override
  void stopListening() {
    _service.dispose();
  }
}