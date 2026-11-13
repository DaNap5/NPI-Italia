abstract class LinearAccelerometerRepository {
  bool get isSupported;

  void startListening({
    required Function(double accelerationZ) onAcceleration,
    Function(Object)? onError,
  });

  void stopListening();
}