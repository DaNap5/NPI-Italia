import '../../models/swipe_state.dart';

class ProcessTiltUseCase {
  static const double _armThreshold = 0.75;
  static const double _startReturnThreshold = 0.70;
  static const double _releaseZone = 0.30;
  
  // REDUCIDO: De 300ms a 200ms. Exige un "latigazo" real y rápido.
  // Si tardas más de esto en volver al centro, se considera una cancelación.
  static const double _maxTransitTime = 0.200; 
  
  static const SwipeIdle _idleInstance = SwipeIdle();

  SwipeState execute({
    required SwipeState currentState,
    required double normalizedTilt,
    required double dt,
  }) {
    if (currentState is SwipePanning || currentState is SwipeAnimating) {
      return currentState;
    }

    final double clampedTilt = normalizedTilt.clamp(-1.0, 1.0);
    final double absTilt = clampedTilt.abs();
    
    SwipeDecision currentArmedDecision = SwipeDecision.none;
    double currentReturningTime = 0.0;

    if (currentState is SwipeTilting) {
      currentArmedDecision = currentState.armedDecision;
      currentReturningTime = currentState.returningTime;
    }

    if (currentArmedDecision != SwipeDecision.none) {
      // 1. Lógica de Tiempo de Tránsito (Latigazo)
      if (absTilt < _startReturnThreshold) {
        currentReturningTime += dt; // Sumamos tiempo mientras baja el ángulo
      } else {
        currentReturningTime = 0.0; // Reseteamos si se arrepiente y vuelve a subir
      }

      if (absTilt < _releaseZone) {
        if (currentReturningTime <= _maxTransitTime) {
          // LATIGAZO VÁLIDO: Retorno veloz e intencionado
          return SwipeTilting(
            normalizedTilt: clampedTilt,
            progress: currentArmedDecision == SwipeDecision.save ? 1.0 : -1.0,
            decision: currentArmedDecision,
          );
        } else {
          // VUELTA LENTA: El usuario ha acompañado la tarjeta despacio para cancelar
          currentArmedDecision = SwipeDecision.none;
          currentReturningTime = 0.0;
        }
      } else {
        // CONGELACIÓN VISUAL MIENTRAS ESTÁ ARMADO
        if (currentState is SwipeTilting &&
            currentState.armedDecision == currentArmedDecision &&
            currentState.progress.abs() == 1.0 &&
            currentState.returningTime == currentReturningTime) {
          return currentState; // Misma instancia en memoria, ahorra rebuilds
        }

        return SwipeTilting(
          normalizedTilt: clampedTilt,
          progress: currentArmedDecision == SwipeDecision.save ? 1.0 : -1.0,
          armedDecision: currentArmedDecision,
          returningTime: currentReturningTime,
          decision: SwipeDecision.none,
        );
      }
    } else {
      if (clampedTilt > _armThreshold) {
        currentArmedDecision = SwipeDecision.save;
      } else if (clampedTilt < -_armThreshold) {
        currentArmedDecision = SwipeDecision.discard;
      }
    }

    // Reposo absoluto
    if (absTilt < 0.10 && currentArmedDecision == SwipeDecision.none) {
      return currentState is SwipeIdle ? currentState : _idleInstance;
    }

    // Movimiento fluido si no está armado
    double visualProgress = (clampedTilt / _armThreshold).clamp(-1.0, 1.0);
    if (currentArmedDecision == SwipeDecision.save) visualProgress = 1.0;
    if (currentArmedDecision == SwipeDecision.discard) visualProgress = -1.0;

    return SwipeTilting(
      normalizedTilt: clampedTilt,
      progress: visualProgress,
      armedDecision: currentArmedDecision,
      returningTime: currentReturningTime,
      decision: SwipeDecision.none,
    );
  }
}