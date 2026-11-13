enum FloorMotion {
  up,
  down,
  none,
}

enum FloorMotionError {
  none,
  topFloorReached,    // Intentó subir estando en Quinta (índice 6)
  bottomFloorReached, // Intentó bajar estando en Sótano (índice 0)
  insufficientMotion, // Hizo el gesto pero sin fuerza/ángulo suficiente
  excessiveMotion,    // Movimiento demasiado brusco / sacudida fuerte
}