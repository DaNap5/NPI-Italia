import '../../models/swipe_state.dart';

class ProcessTiltUseCase {
  static const double _tiltDecisionThreshold = 0.75; 
  static const double _releaseZone = 0.25; 
  static const double _snapVelocityThreshold = 1.5; 

  SwipeState execute({
    required SwipeState currentState,
    required double normalizedTilt,
    required double tiltVelocity,
  }) {
    if (currentState is SwipePanning || currentState is SwipeAnimating) {
      return currentState;
    }

    final double clampedTilt = normalizedTilt.clamp(-1.0, 1.0);
    SwipeDecision currentArmedDecision = SwipeDecision.none;

    if (currentState is SwipeTilting) {
      currentArmedDecision = currentState.armedDecision;
    }

    // SI LA DECISIÓN YA ESTÁ ARMADA
    if (currentArmedDecision != SwipeDecision.none) {
      // 1. ¿Ha vuelto el usuario a la zona neutral para liberar la tarjeta?
      if (clampedTilt.abs() < _releaseZone) {
        if (tiltVelocity > _snapVelocityThreshold) {
          // LATIGAZO RÁPIDO: Dispara la tarjeta
          return SwipeTilting(
            normalizedTilt: clampedTilt,
            progress: currentArmedDecision == SwipeDecision.save ? 1.0 : -1.0,
            decision: currentArmedDecision, 
          );
        } else {
          // VUELTA LENTA: El usuario se arrepiente, desarmamos.
          currentArmedDecision = SwipeDecision.none;
          // (Continúa hacia abajo para actualizar progresivamente)
        }
      } else {
        // 2. ESTÁ ARMADA PERO SIGUE INCLINADA: Congelamos el movimiento visual.
        // Al mantener progress en 1.0 o -1.0, la UI no se mueve aunque el móvil tiemble.
        return SwipeTilting(
          normalizedTilt: clampedTilt,
          progress: currentArmedDecision == SwipeDecision.save ? 1.0 : -1.0,
          armedDecision: currentArmedDecision,
          decision: SwipeDecision.none,
        );
      }
    } 
    // SI LA DECISIÓN NO ESTÁ ARMADA AÚN
    else {
      if (clampedTilt > _tiltDecisionThreshold) {
        currentArmedDecision = SwipeDecision.save;
      } else if (clampedTilt < -_tiltDecisionThreshold) {
        currentArmedDecision = SwipeDecision.discard;
      }
    }

    // 3. REPOSO ABSOLUTO
    if (clampedTilt.abs() < 0.10 && currentArmedDecision == SwipeDecision.none) {
      return const SwipeIdle();
    }

    // 4. MOVIMIENTO VISUAL FLUIDO (Si recién se arma en este frame, lo congela al tope)
    double visualProgress = (clampedTilt / _tiltDecisionThreshold).clamp(-1.0, 1.0);
    if (currentArmedDecision == SwipeDecision.save) visualProgress = 1.0;
    if (currentArmedDecision == SwipeDecision.discard) visualProgress = -1.0;

    return SwipeTilting(
      normalizedTilt: clampedTilt,
      progress: visualProgress, 
      armedDecision: currentArmedDecision,
      decision: SwipeDecision.none,
    );
  }
}