// Miscellanea naviga tra servizi universitari e categorie del Comedor e mostra il mock Leap Motion.
// Questo modello rappresenta lo stato della mano e il nome della gesture rilevata.
import 'package:flutter/foundation.dart';

@immutable
class GestureSnapshot {
  final bool handDetected;
  final String gestureName;

  const GestureSnapshot({
    required this.handDetected,
    required this.gestureName,
  });

  static const mock = GestureSnapshot(
    handDetected: true,
    gestureName: 'Mano abierta',
  );

  static const returnGestureMock = GestureSnapshot(
    handDetected: true,
    gestureName: 'Gesto de regreso',
  );
}
