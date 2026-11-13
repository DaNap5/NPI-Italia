import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:npi/data/repositories/location_repository.dart';
import 'package:npi/ui/orientation/directions_page.dart';
import 'package:npi/ui/orientation/widgets/floor_map.dart';
import 'package:npi/ui/orientation/widgets/inside_view.dart';

import 'support/fake_location_repository.dart';

void main() {
  Future<void> openDirections(
    WidgetTester tester, {
    required bool outside,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => DirectionsPage(
                    locationRepository: FakeLocationRepository(
                      FacultyProximity.near,
                    ),
                  ),
                ),
              ),
              child: const Text('Abrir rutas'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir rutas'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.text(outside ? 'Fuera de la facultad' : 'Dentro de la facultad'),
    );
    await tester.pumpAndSettle();
    if (outside) {
      await tester.tap(find.text('Edificio auxiliar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Llévame a la Entrada'));
    } else {
      await tester.scrollUntilVisible(find.text('Puerta de la facultad'), 100);
      await tester.tap(find.text('Puerta de la facultad'));
    }
    await tester.pumpAndSettle();
    await tester.tap(find.text('No'));
    await tester.pumpAndSettle();
    expect(find.text('¿Cómo quieres indicar tu origen?'), findsOneWidget);
  }

  Future<void> tapMapPoint(WidgetTester tester, Offset normalized) async {
    final map = find.byType(FloorMap);
    final rect = floorImageRect(tester.getSize(map));
    final point = projectMapPoint(rect, normalized);
    await tester.tapAt(tester.getTopLeft(map) + point);
    await tester.pump();
  }

  testWidgets(
    'QR mock returns to the method choice and starts the indoor guide',
    (tester) async {
      await openDirections(tester, outside: false);
      await tester.tap(find.text('Escanear un QR'));
      await tester.pumpAndSettle();
      expect(find.text('Simular lectura de QR'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('¿Cómo quieres indicar tu origen?'), findsOneWidget);
      await tester.tap(find.text('Escanear un QR'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simular lectura de QR'));
      await tester.pumpAndSettle();
      expect(find.text('Puerta 2.7'), findsOneWidget);
      for (var i = 0; i < 2; i++) {
        await tester.ensureVisible(find.byTooltip('Siguiente paso'));
        await tester.tap(find.byTooltip('Siguiente paso'));
        await tester.pumpAndSettle();
      }
      expect(find.text('Puerta facultad'), findsOneWidget);
      expect(find.text('Has llegado a tu destino'), findsOneWidget);
    },
  );

  testWidgets(
    'map polygons flash, reject keeps map, and confirm starts combined guide',
    (tester) async {
      await openDirections(tester, outside: true);
      await tester.tap(find.text('Seleccionar en el mapa'));
      await tester.pumpAndSettle();
      expect(find.text('Planta: Segunda'), findsOneWidget);

      await tapMapPoint(tester, const Offset(650 / 1024, 260 / 768));
      expect(
        tester.widget<FloorMap>(find.byType(FloorMap)).selectedZoneId,
        'aulas-2',
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        tester.widget<FloorMap>(find.byType(FloorMap)).selectedZoneId,
        isNull,
      );
      expect(
        find.text('¿Quieres seleccionar el aula 2.7 como origen?'),
        findsNothing,
      );

      await tapMapPoint(tester, const Offset(850 / 1024, 435 / 768));
      expect(
        tester.widget<FloorMap>(find.byType(FloorMap)).selectedZoneId,
        'classroom-2-7',
      );
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(
        find.text('¿Quieres seleccionar el aula 2.7 como origen?'),
        findsOneWidget,
      );
      await tester.tap(find.text('No'));
      await tester.pumpAndSettle();
      expect(find.text('Planta: Segunda'), findsOneWidget);

      await tapMapPoint(tester, const Offset(850 / 1024, 435 / 768));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sí'));
      await tester.pumpAndSettle();
      expect(find.text('Selecciona tu origen'), findsNothing);
      expect(find.text('Puerta 2.7'), findsOneWidget);
      for (var i = 0; i < 4; i++) {
        await tester.ensureVisible(find.byTooltip('Siguiente paso'));
        await tester.tap(find.byTooltip('Siguiente paso'));
        await tester.pumpAndSettle();
      }
      expect(find.text('Puerta edificio Auxiliar'), findsOneWidget);
      expect(find.text('Has llegado a tu destino'), findsOneWidget);
    },
  );

  testWidgets('map Back returns to origin choice without selecting a route', (
    tester,
  ) async {
    await openDirections(tester, outside: false);
    await tester.tap(find.text('Seleccionar en el mapa'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('¿Cómo quieres indicar tu origen?'), findsOneWidget);
    expect(find.text('Puerta 2.7'), findsNothing);
  });

  testWidgets('standalone Explore faculty keeps its information panel', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: InsideView()));
    await tester.pumpAndSettle();
    expect(find.text('Planta: Baja'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('zone-marker-classroom-2-7')),
      findsNothing,
    );
    await tester.tap(find.byKey(const ValueKey('zone-marker-hall')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('zone-info-panel')), findsOneWidget);
    expect(find.text('Hall'), findsWidgets);
  });
}
