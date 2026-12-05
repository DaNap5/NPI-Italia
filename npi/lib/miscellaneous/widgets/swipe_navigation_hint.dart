// Miscellanea naviga tra servizi universitari e categorie del Comedor e mostra il mock Leap Motion.
// Questo widget espone le frecce per navigare tra le schermate fisse.
import 'package:flutter/material.dart';

class SwipeNavigationHint extends StatelessWidget {
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  const SwipeNavigationHint({
    super.key,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: onPrevious,
          tooltip: 'Pantalla anterior',
          visualDensity: VisualDensity.compact,
          icon: const Icon(
            Icons.keyboard_arrow_up,
            color: Colors.white,
            size: 30,
          ),
        ),
        const Flexible(
          child: Text(
            'Usa las flechas para navegar',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              letterSpacing: 0.35,
            ),
          ),
        ),
        IconButton(
          onPressed: onNext,
          tooltip: 'Pantalla siguiente',
          visualDensity: VisualDensity.compact,
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: Colors.white,
            size: 30,
          ),
        ),
      ],
    );
  }
}
