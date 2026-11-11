enum SwipeDecision { none, save, discard }

class SwipeState {
  const SwipeState({
    required this.dragOffset,
    required this.progress,
    required this.decision,
    required this.mustResetToCenter,
  });

  final double dragOffset;
  final double progress; // 0.0 a 1.0 para la UI
  final SwipeDecision decision;
  final bool mustResetToCenter;

  factory SwipeState.initial() {
    return const SwipeState(
      dragOffset: 0.0,
      progress: 0.0,
      decision: SwipeDecision.none,
      mustResetToCenter: false,
    );
  }

  SwipeState copyWith({
    double? dragOffset,
    double? progress,
    SwipeDecision? decision,
    bool? mustResetToCenter,
  }) {
    return SwipeState(
      dragOffset: dragOffset ?? this.dragOffset,
      progress: progress ?? this.progress,
      decision: decision ?? this.decision,
      mustResetToCenter: mustResetToCenter ?? this.mustResetToCenter,
    );
  }
}