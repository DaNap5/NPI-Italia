import 'package:flutter/material.dart';

class WaypointGuide extends StatelessWidget {
  const WaypointGuide({
    super.key,
    required this.waypoints,
    required this.currentIndex,
    required this.onPrevious,
    required this.onNext,
    required this.onHome,
  });

  final List<String> waypoints;
  final int currentIndex;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onHome;

  Widget _placeholder(
    String label, {
    required double height,
    required bool showArrow,
    required Key key,
  }) {
    return Semantics(
      image: true,
      label: label,
      child: Container(
        key: key,
        height: height,
        width: double.infinity,
        color: Colors.black,
        child: Stack(
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 20),
                ),
              ),
            ),
            if (showArrow)
              const Align(
                alignment: Alignment.bottomCenter,
                child: Icon(Icons.arrow_upward, color: Colors.white, size: 56),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = waypoints[currentIndex];
    final hasPrevious = currentIndex > 0;
    final hasNext = currentIndex < waypoints.length - 1;
    final next = hasNext ? waypoints[currentIndex + 1] : null;

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        key: ValueKey('guide-step-$currentIndex'),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _placeholder(
              current,
              height: constraints.maxHeight >= 600 ? 360 : 220,
              showArrow: hasNext,
              key: const ValueKey('current-waypoint-image'),
            ),
            if (next != null) ...[
              const SizedBox(height: 16),
              Text(
                'Ve hacia $next',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              _placeholder(
                next,
                height: 128,
                showArrow: false,
                key: const ValueKey('next-waypoint-image'),
              ),
            ] else ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('Has llegado a tu destino'),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: onHome,
                        child: const Text('Volver a pantalla de inicio'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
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
                    onPressed: onNext,
                    icon: const Icon(Icons.arrow_forward),
                    iconSize: 56,
                    tooltip: 'Siguiente paso',
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
