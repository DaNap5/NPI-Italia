enum SwipeDecision { none, save, discard }

class SwipeState {
  final double dragOffset;
  final double progress;
  final double rotation; // Nuevo: Ángulo de rotación en radianes
  final SwipeDecision decision;
  final bool mustResetToCenter;

  const SwipeState({
    required this.dragOffset,
    required this.progress,
    this.rotation = 0.0,
    required this.decision,
    this.mustResetToCenter = false,
  });

  factory SwipeState.initial() => const SwipeState(
        dragOffset: 0.0,
        progress: 0.0,
        rotation: 0.0,
        decision: SwipeDecision.none,
      );

  SwipeState copyWith({
    double? dragOffset,
    double? progress,
    double? rotation,
    SwipeDecision? decision,
    bool? mustResetToCenter,
  }) {
    return SwipeState(
      dragOffset: dragOffset ?? this.dragOffset,
      progress: progress ?? this.progress,
      rotation: rotation ?? this.rotation,
      decision: decision ?? this.decision,
      mustResetToCenter: mustResetToCenter ?? this.mustResetToCenter,
    );
  }
}