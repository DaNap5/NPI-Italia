import '../models/swipe_state.dart';

class ProcessTiltUseCase {
  static const double _dismissDistance = 150.0;
  static const double _resetThresholdX = 0.3;

  SwipeState execute({
    required SwipeState currentState,
    required double normalizedX,
    required bool isVertical,
  }) {
    // Regla 1: Si no está en vertical, volver al centro
    if (!isVertical) {
      return currentState.copyWith(dragOffset: 0.0, progress: 0.0);
    }

    // Regla 2: Obligar a volver al centro neutro tras un descarte previo
    if (currentState.mustResetToCenter) {
      if (normalizedX.abs() < _resetThresholdX) {
        return currentState.copyWith(
          mustResetToCenter: false,
          dragOffset: 0.0,
          progress: 0.0,
        );
      }
      return currentState.copyWith(dragOffset: 0.0, progress: 0.0);
    }

    // Regla 3: Calcular offset y progreso
    final double targetOffset = normalizedX * _dismissDistance;
    final double progress =
        (targetOffset.abs() / (_dismissDistance * 0.8)).clamp(0.0, 1.0);

    // Regla 4: Evaluar decisión de descarte
    SwipeDecision decision = SwipeDecision.none;
    if (targetOffset >= _dismissDistance) {
      decision = SwipeDecision.save;
    } else if (targetOffset <= -_dismissDistance) {
      decision = SwipeDecision.discard;
    }

    return currentState.copyWith(
      dragOffset: targetOffset,
      progress: progress,
      decision: decision,
    );
  }
}