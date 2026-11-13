import 'package:flutter/material.dart';

class NavigationControls extends StatelessWidget {
  const NavigationControls({
    super.key,
    required this.hasPrevious,
    required this.hasNext,
    required this.onPrevious,
    required this.onNext,
    required this.automaticValidation,
    required this.waypointReached,
    required this.locationUnavailable,
  });

  final bool hasPrevious;
  final bool hasNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final bool automaticValidation;
  final bool waypointReached;
  final bool locationUnavailable;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (hasPrevious)
          IconButton(
            onPressed: onPrevious,
            icon: const Icon(Icons.arrow_back),
            iconSize: 56,
            tooltip: 'Paso anterior',
          ),
        const Spacer(),
        if (hasNext)
          IconButton(
            onPressed:
                !automaticValidation ||
                waypointReached ||
                locationUnavailable
                ? onNext
                : null,
            icon: const Icon(Icons.arrow_forward),
            iconSize: 56,
            tooltip: 'Siguiente paso',
          ),
      ],
    );
  }
}
