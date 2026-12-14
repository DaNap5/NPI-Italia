// Miscellanea naviga tra servizi universitari e categorie del Comedor e mostra il mock Leap Motion.
// Questo widget presenta il titolo e il sottotitolo di una schermata.
import 'package:flutter/material.dart';

class Header extends StatelessWidget {
  final String title;
  final String subtitle;
  final double titleFontSize;
  final double subtitleFontSize;

  const Header({
    super.key,
    required this.title,
    required this.subtitle,
    this.titleFontSize = 29,
    this.subtitleFontSize = 15,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isPortrait = size.height > size.width;
    final effectiveTitleSize = isPortrait
        ? (titleFontSize * 1.35).clamp(38.0, 64.0)
        : titleFontSize;
    final effectiveSubtitleSize = isPortrait
        ? (subtitleFontSize * 1.2).clamp(16.0, 24.0)
        : subtitleFontSize;

    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: effectiveTitleSize,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.7,
              height: 1.12,
            ),
          ),
          SizedBox(height: isPortrait ? 10 : 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.92),
              fontSize: effectiveSubtitleSize,
              letterSpacing: 0.3,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
