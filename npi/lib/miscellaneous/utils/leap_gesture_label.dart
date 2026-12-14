// Miscellanea collega gli eventi Leap Motion alle interazioni dell'interfaccia.
// Questo helper traduce i gesti riconosciuti in etichette leggibili in spagnolo.
import 'package:npi/miscellaneous/input/leap_event.dart';

String spanishLeapGestureLabel(LeapGestureType gesture) => switch (gesture) {
  LeapGestureType.swipeLeft => 'Categoría siguiente',
  LeapGestureType.swipeRight => 'Categoría anterior',
  LeapGestureType.swipeUp => 'Pantalla siguiente',
  LeapGestureType.swipeDown => 'Pantalla anterior',
  LeapGestureType.tiltUp => 'Página interna siguiente',
  LeapGestureType.tiltDown => 'Página interna anterior',
  LeapGestureType.tiltLeft => 'Categoría siguiente',
  LeapGestureType.tiltRight => 'Categoría anterior',
  LeapGestureType.openHand => 'Mano abierta · puntero',
  LeapGestureType.closedFist => 'Volver al inicio',
  LeapGestureType.pinch => 'Seleccionar',
};
