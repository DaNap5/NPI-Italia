abstract class TiltRepository {
  bool get isSupported;

  void startListening({
    required void Function(
      double ax,
      double ay,
      double az,
      double gx,
      double gy,
      double gz,
    ) onSensorUpdate,
    Duration samplingPeriod = const Duration(milliseconds: 16), // ~60 Hz máximo
  });

  void stopListening();
}