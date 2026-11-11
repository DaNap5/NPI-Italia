import '../../models/swipe_state.dart';

class ProcessPanUseCase {
  static const double _dismissThresholdRatio = 0.35; // Umbral del 35%
  static const double _velocityThreshold = 500.0;

  SwipeState updateDrag({
    required SwipeState currentState,
    required double deltaX,
    required double dragRatio, // currentRatio (Offset / ScreenWidth)
  }) {
    final double newOffset = currentState.dragOffset + deltaX;

    // Normalizamos para que a 0.35 (35% de la pantalla) el progreso sea 1.0 exacto
    final double normalizedProgress = (dragRatio / _dismissThresholdRatio).clamp(-1.0, 1.0);

    return currentState.copyWith(
      dragOffset: newOffset,
      progress: normalizedProgress,
      decision: SwipeDecision.none,
    );
  }

  SwipeState evaluateEnd({
    required SwipeState currentState,
    required double velocityX,
    required double currentDragRatio,
  }) {
    final bool isDismissedRight = currentDragRatio > _dismissThresholdRatio || velocityX > _velocityThreshold;
    final bool isDismissedLeft = currentDragRatio < -_dismissThresholdRatio || velocityX < -_velocityThreshold;

    if (isDismissedRight) {
      return currentState.copyWith(decision: SwipeDecision.save);
    } else if (isDismissedLeft) {
      return currentState.copyWith(decision: SwipeDecision.discard);
    }

    return currentState.copyWith(
      decision: SwipeDecision.none,
      mustResetToCenter: true,
    );
  }
}