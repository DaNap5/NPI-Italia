import 'package:flutter/material.dart';
import 'package:npi/ui/orientation/models/waypoint.dart';

class WaypointGuide extends StatelessWidget {
  const WaypointGuide({
    super.key,
    required this.waypoints,
    required this.currentIndex,
    required this.onPrevious,
    required this.onNext,
    required this.onHome,
  });

  final List<Waypoint> waypoints;
  final int currentIndex;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onHome;

  Widget _waypointImage(
    BuildContext context,
    Waypoint waypoint, {
    required double height,
    required bool showArrow,
    required Key key,
    required bool interactive,
  }) {
    final image = ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.asset(
        waypoint.image,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => ColoredBox(
          color: Colors.black,
          child: Center(
            child: Text(
              waypoint.name,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 20),
            ),
          ),
        ),
      ),
    );

    final content = Stack(
      key: key,
      children: [
        image,
        if (showArrow)
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 48),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: Icon(waypoint.direction, color: Colors.white, size: 76),
              ),
            ),
          ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: ColoredBox(
            color: Colors.black54,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Text(
                waypoint.name,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ),
        ),
      ],
    );

    final semanticContent = Semantics(
      image: true,
      label: waypoint.name,
      child: content,
    );

    if (!interactive) return semanticContent;

    return Semantics(
      button: true,
      label: 'Abrir imagen de ${waypoint.name}',
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showFullImage(context, waypoint),
        child: semanticContent,
      ),
    );
  }

  void _showFullImage(BuildContext context, Waypoint waypoint) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: Stack(
          children: [
            InteractiveViewer(
              child: Image.asset(
                waypoint.image,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(waypoint.name),
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                tooltip: 'Cerrar imagen',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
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
            _waypointImage(
              context,
              current,
              height: constraints.maxHeight >= 600 ? 360 : 220,
              showArrow: hasNext || current.id == 'auxiliary_door',
              key: const ValueKey('current-waypoint-image'),
              interactive: false,
            ),
            if (next != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade200, width: 1.5),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.directions,
                      color: Colors.blue.shade700,
                      size: 26,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          style: const TextStyle(
                            fontSize: 18,
                            height: 1.3,
                            color: Color(0xFF0F172A),
                          ),
                          children: [
                            TextSpan(
                              text: 'Indicaciones: ',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Colors.blue.shade800,
                              ),
                            ),
                            TextSpan(
                              text: 've hacia ${next.name}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _waypointImage(
                context,
                next,
                height: 128,
                showArrow: false,
                key: const ValueKey('next-waypoint-image'),
                interactive: true,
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
                    iconSize: 76,
                    tooltip: 'Paso anterior',
                  ),
                const Spacer(),
                if (hasNext)
                  IconButton(
                    onPressed: onNext,
                    icon: const Icon(Icons.arrow_forward),
                    iconSize: 76,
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
