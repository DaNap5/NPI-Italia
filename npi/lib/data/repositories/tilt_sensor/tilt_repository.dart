abstract class TiltRepository {
  /// Devuelve si la plataforma actual soporta detección por inclinación
  bool get isSupported;

  /// Inicia la escucha de eventos de inclinación normalizados (-1.0 a 1.0 en X)
  /// y valida si el dispositivo está en posición vertical.
  void startListening({
    required Function(double normalizedX, bool isVertical) onTiltUpdate,
    Function(Object)? onError,
  });

  /// Detiene y limpia los recursos de la escucha
  void stopListening();
}