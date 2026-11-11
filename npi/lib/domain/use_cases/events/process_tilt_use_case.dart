import 'dart:math' as math;
import '../../models/swipe_state.dart';

class ProcessTiltUseCase {
  static const double _tiltDecisionThreshold = 0.75; 
  static const double _maxRotationAngle = math.pi / 12; // Unos 15 grados de giro máximo

  SwipeState execute({
    required SwipeState currentState,
    required double normalizedX, 
    required bool isVertical,
  }) {
    if (!isVertical) return currentState;

    // Zona muerta para ignorar pequeños temblores de la mano
    if (normalizedX.abs() < 0.15) {
      return currentState.copyWith(
        dragOffset: 0.0,
        progress: 0.0,
        rotation: 0.0, // Resetea la rotación
        decision: SwipeDecision.none,
      );
    }

    final double clampedTilt = normalizedX.clamp(-1.0, 1.0);
    
    // Rotación invertida para el efecto péndulo
    final double pendulumRotation = -clampedTilt * _maxRotationAngle;

    SwipeDecision decision = SwipeDecision.none;
    if (clampedTilt > _tiltDecisionThreshold) {
      decision = SwipeDecision.save;
    } else if (clampedTilt < -_tiltDecisionThreshold) {
      decision = SwipeDecision.discard;
    }

    return currentState.copyWith(
      dragOffset: clampedTilt * 180.0, // Un ligero desplazamiento extra acompaña el efecto visual
      progress: clampedTilt,
      rotation: pendulumRotation, // Aplicamos el ángulo calculado
      decision: decision,
    );
  }
}