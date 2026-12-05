// Miscellanea collega gli eventi Leap Motion alle interazioni dell'interfaccia.
// Questo helper traduce i gesti riconosciuti in etichette leggibili in spagnolo.
import 'package:npi/miscellaneous/input/leap_event.dart';

String spanishLeapGestureLabel(LeapGestureType gesture) => switch (gesture) {
  LeapGestureType.swipeLeft => 'Categoría anterior',
  LeapGestureType.swipeRight => 'Categoría siguiente',
  LeapGestureType.swipeUp => 'Pantalla siguiente',
  LeapGestureType.swipeDown => 'Pantalla anterior',
  LeapGestureType.tiltUp => 'Página interna siguiente',
  LeapGestureType.tiltDown => 'Página interna anterior',
  LeapGestureType.openHand => 'Mano abierta',
  LeapGestureType.closedFist => 'Volver al inicio',
  LeapGestureType.pinch => 'Pellizco',
};
