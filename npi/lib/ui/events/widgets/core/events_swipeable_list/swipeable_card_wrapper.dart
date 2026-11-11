import 'package:flutter/material.dart';

class SwipeableCardWrapper extends StatelessWidget {
  const SwipeableCardWrapper({
    super.key,
    required this.child,
    required this.dragOffset,
    required this.isAnimating,
    required this.onPanStart,
    required this.onPanUpdate,
    required this.onPanEnd,
  });

  final Widget child;
  final double dragOffset;
  final bool isAnimating;
  final GestureDragStartCallback onPanStart;
  final GestureDragUpdateCallback onPanUpdate;
  final GestureDragEndCallback onPanEnd;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: onPanStart,
      onPanUpdate: onPanUpdate,
      onPanEnd: onPanEnd,
      child: AnimatedContainer(
        duration: isAnimating
            ? const Duration(milliseconds: 200)
            : Duration.zero,
        curve: Curves.easeOut,
        // Traslación lineal pura en el eje X sin rotación
        transform: Matrix4.translationValues(dragOffset, 0.0, 0.0),
        child: child,
      ),
    );
  }
}