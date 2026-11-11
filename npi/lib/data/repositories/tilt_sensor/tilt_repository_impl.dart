import 'dart:async';
import 'package:sensors_plus/sensors_plus.dart';
import 'tilt_repository.dart';

class TiltRepositoryImpl implements TiltRepository {
  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;

  @override
  // Por simplicidad asumimos true. En un entorno de producción estricto, 
  // podrías verificar la existencia del sensor antes.
  bool get isSupported => true; 

  @override
  void startListening({
    required void Function(double x, double y, double z) onTiltUpdate,
  }) {
    // Cancelamos cualquier suscripción activa para evitar duplicados
    stopListening();

    // Usamos accelerometerEventStream porque INCLUYE la gravedad,
    // lo cual es estrictamente necesario para que nuestra función math.atan2()
    // en el ViewModel pueda deducir la postura física del dispositivo.
    _accelerometerSubscription = accelerometerEventStream().listen(
      (AccelerometerEvent event) {
        // Invertimos el eje X dependiendo de si es iOS o Android si notas
        // que el movimiento va al revés, aunque los valores estándar suelen ser:
        // x: lateral, y: vertical, z: profundidad.
        onTiltUpdate(event.x, event.y, event.z);
      },
      onError: (error) {
        // Fallback silencioso si el hardware del sensor falla
        // debugPrint('Error en el sensor de acelerómetro: $error');
      },
      cancelOnError: true,
    );
  }

  @override
  void stopListening() {
    _accelerometerSubscription?.cancel();
    _accelerometerSubscription = null;
  }
}