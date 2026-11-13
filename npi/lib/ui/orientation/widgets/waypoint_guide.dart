import 'package:flutter/material.dart';
import 'package:npi/ui/orientation/models/waypoint.dart';
import 'package:npi/ui/orientation/widgets/navigation_controls.dart';

class WaypointGuide extends StatelessWidget {
  const WaypointGuide({
    super.key,
    required this.waypoints,
    required this.currentIndex,
    required this.onPrevious,
    required this.onNext,
    required this.onHome,
    required this.distanceMeters,
    required this.waypointReached,
    required this.automaticValidation,
    required this.locationUnavailable,
    required this.trackedWaypointName,
  });

  final List<Waypoint> waypoints;
  final int currentIndex;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onHome;
  final double? distanceMeters;
  final bool waypointReached;
  final bool automaticValidation;
  final bool locationUnavailable;
  final String? trackedWaypointName;

  Widget _waypointImage(
    BuildContext context,
    Waypoint waypoint, {
    required double height,
    required bool showArrow,
    required Key key,
    required bool interactive,
  }) {
    final image = Image.asset(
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
    );

    final content = ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        key: key,
        children: [
          image,
          if (showArrow)
            Positioned(
              left: 0,
              right: 0,
              bottom: 44,
              child: Icon(
                waypoint.direction,
                color: Colors.white,
                size: 56,
                shadows: const [
                  Shadow(color: Colors.black, blurRadius: 6),
                ],
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ColoredBox(
              color: Colors.black54,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Text(
                  waypoint.name,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          ),
        ],
      ),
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
      builder: (context, _) => Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              key: ValueKey('guide-step-$currentIndex'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: hasNext ? 5 : 6,
                  child: _waypointImage(
                    context,
                    current,
                    height: double.infinity,
                    showArrow: hasNext,
                    key: const ValueKey('current-waypoint-image'),
                    interactive: false,
                  ),
                ),
                if (automaticValidation) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      locationUnavailable
                          ? 'Navegación manual'
                          : distanceMeters == null
                          ? 'Calculando distancia...'
                          : waypointReached
                          ? 'Has llegado a ${trackedWaypointName ?? "tu destino"}'
                          : '${distanceMeters!.toStringAsFixed(0)} m hasta '
                              '${trackedWaypointName ?? "el siguiente punto"}',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
                if (next != null) ...[
                  Text(
                    'Siguiente punto: ${next.name}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Expanded(
                    flex: 2,
                    child: _waypointImage(
                      context,
                      next,
                      height: double.infinity,
                      showArrow: false,
                      key: const ValueKey('next-waypoint-image'),
                      interactive: true,
                    ),
                  ),
                ] else ...[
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
                NavigationControls(
                  hasPrevious: hasPrevious,
                  hasNext: hasNext,
                  onPrevious: onPrevious,
                  onNext: onNext,
                  automaticValidation: automaticValidation,
                  waypointReached: waypointReached,
                  locationUnavailable: locationUnavailable,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
