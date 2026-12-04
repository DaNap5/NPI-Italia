// Miscellanea naviga tra servizi universitari e categorie del Comedor e mostra il mock Leap Motion.
// Questo widget crea lo sfondo luminoso del Comedor senza immagini esterne.
import 'dart:ui';

import 'package:flutter/material.dart';

class ComedorBackground extends StatelessWidget {
  final Widget child;
  final Color glowColor;

  const ComedorBackground({
    super.key,
    required this.child,
    this.glowColor = const Color(0xFFFFB42E),
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.hardEdge,
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF090F1D),
                Color(0xFF101A29),
                Color(0xFF090D17),
              ],
            ),
          ),
        ),
        _glowOrb(top: -105, left: -88, size: 270, color: glowColor),
        _glowOrb(top: 190, right: -138, size: 310, color: glowColor),
        _glowOrb(bottom: 110, left: -155, size: 280, color: glowColor),
        _glowOrb(bottom: -155, right: -100, size: 300, color: glowColor),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.26),
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.38),
                ],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }

  Widget _glowOrb({
    double? top,
    double? right,
    double? bottom,
    double? left,
    required double size,
    required Color color,
  }) {
    return Positioned(
      top: top,
      right: right,
      bottom: bottom,
      left: left,
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                color.withValues(alpha: 0.58),
                color.withValues(alpha: 0.2),
                color.withValues(alpha: 0),
              ],
              stops: const [0, 0.42, 1],
            ),
          ),
        ),
      ),
    );
  }
}
