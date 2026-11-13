abstract class GyroscopeRepository {
  bool get isSupported;

  void startListening({
    required Function(double x, double y, double z) onGyroscope,
    Function(Object)? onError,
  });

  void stopListening();
}