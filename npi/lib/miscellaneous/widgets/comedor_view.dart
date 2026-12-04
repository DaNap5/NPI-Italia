// Miscellanea visualizza le categorie del Comedor usando la vista condivisa delle sezioni.
// Questo adattatore mantiene la navigazione e le etichette specifiche della Cafeteria.
import 'package:flutter/material.dart';

import '../data/cafeteria_categories.dart';
import '../data/service_catalog.dart';
import '../models/gesture_snapshot.dart';
import 'service_section_view.dart';

class ComedorView extends StatelessWidget {
  final GestureSnapshot gestureSnapshot;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback onReturnToHome;
  final VoidCallback onMockReturnGesture;

  const ComedorView({
    super.key,
    required this.gestureSnapshot,
    required this.onPrevious,
    required this.onNext,
    required this.onReturnToHome,
    required this.onMockReturnGesture,
  });

  @override
  Widget build(BuildContext context) {
    final service = serviceCatalog.firstWhere(
      (option) => option.id == 'cafeteria',
    );

    return ServiceSectionView(
      key: const ValueKey('cafeteria-section'),
      service: service,
      categories: cafeteriaCategories,
      gestureSnapshot: gestureSnapshot,
      onPrevious: onPrevious,
      onNext: onNext,
      onReturnToHome: onReturnToHome,
      onMockReturnGesture: onMockReturnGesture,
      returnGestureLabel: 'Simular gesto para volver',
      returnGestureTooltip:
          'Simular gesto Leap Motion para volver a servicios',
    );
  }
}
