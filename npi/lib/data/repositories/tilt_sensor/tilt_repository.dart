abstract class TiltRepository {
  /// Indica si el hardware del dispositivo soporta los sensores necesarios.
  bool get isSupported;

  /// Comienza a escuchar los eventos del acelerómetro.
  /// Emite los valores crudos de los ejes X, Y, Z (incluyendo la fuerza de la gravedad).
  void startListening({
    required void Function(double x, double y, double z) onTiltUpdate,
  });

  /// Detiene la escucha de eventos para liberar recursos.
  void stopListening();
}