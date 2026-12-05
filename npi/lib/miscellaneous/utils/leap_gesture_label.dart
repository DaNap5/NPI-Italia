// Miscellanea collega gli eventi Leap Motion alle interazioni dell'interfaccia.
// Questo helper traduce i gesti riconosciuti in etichette leggibili in spagnolo.
import 'package:npi/miscellaneous/input/leap_event.dart';

String spanishLeapGestureLabel(LeapGestureType gesture) => switch (gesture) {
  LeapGestureType.swipeLeft => 'Deslizar izquierda',
  LeapGestureType.swipeRight => 'Gesto de regreso',
  LeapGestureType.swipeUp => 'Deslizar arriba',
  LeapGestureType.swipeDown => 'Deslizar abajo',
  LeapGestureType.openHand => 'Mano abierta',
  LeapGestureType.closedFist => 'Puño cerrado',
  LeapGestureType.pinch => 'Seleccionar',
};
