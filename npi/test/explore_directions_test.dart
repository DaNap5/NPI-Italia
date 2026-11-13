import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:npi/data/repositories/location_repository.dart';
import 'package:npi/ui/orientation/directions_page.dart';
import 'package:npi/ui/orientation/widgets/floor_map.dart';
import 'package:npi/ui/orientation/widgets/inside_view.dart';

import 'support/fake_location_repository.dart';

void main() {
  Future<void> openEntrance(
    WidgetTester tester, {
    FacultyProximity proximity = FacultyProximity.near,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: InsideView(locationRepository: FakeLocationRepository(proximity)),
      ),
    );
    await tester.pumpAndSettle();
    final map = tester.widget<FloorMap>(find.byType(FloorMap));
    final rect = tester.getRect(find.byType(FloorMap));
    final image = floorImageRect(rect.size);
    final point = projectMapPoint(image, const Offset(.13, .78));
    expect(map.zones.any((zone) => zone.id == 'faculty-entrance'), isTrue);
    expect(map.zones.map((zone) => zone.number).toList(), [1, 2, 3, 4]);
    await tester.tapAt(rect.topLeft + point);
    await tester.pumpAndSettle();
    expect(find.text('Puerta de la facultad'), findsWidgets);
    await tester.tap(find.text('Llévame'));
    await tester.pumpAndSettle();
    expect(find.text('¿Permitir acceso a la ubicación?'), findsNothing);
    expect(find.byKey(const ValueKey('zone-info-panel')), findsNothing);
    expect(find.byType(DirectionsPage), findsOneWidget);
  }

  testWidgets('other zones give button feedback and stay in their panel', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: InsideView()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('zone-marker-hall')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Llévame'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('zone-info-panel')), findsOneWidget);
    expect(find.byType(DirectionsPage), findsNothing);
  });

  testWidgets('directions button stays in the same panel footer', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: InsideView()));
    await tester.pumpAndSettle();
    final buttonBottoms = <double>[];
    for (final id in ['hall', 'faculty-entrance']) {
      await tester.tap(find.byKey(ValueKey('zone-marker-$id')));
      await tester.pumpAndSettle();
      final panel = find.byKey(const ValueKey('zone-info-panel'));
      final button = find.descendant(of: panel, matching: find.text('Llévame'));
      buttonBottoms.add(tester.getRect(button).bottom);
      await tester.tap(find.byTooltip('Cerrar información'));
      await tester.pumpAndSettle();
    }
    expect(buttonBottoms[0], buttonBottoms[1]);
  });

  testWidgets('dismissing entrance panel stays on Explore map', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: InsideView()));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('zone-marker-faculty-entrance')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Cerrar información'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('zone-info-panel')), findsNothing);
    expect(find.byType(DirectionsPage), findsNothing);
    expect(find.byType(InsideView), findsOneWidget);
  });

  testWidgets(
    'entrance near branch uses indoor guide and back returns to map',
    (tester) async {
      await openEntrance(tester);
      expect(find.byKey(const ValueKey('zone-info-panel')), findsNothing);
      expect(find.text('¿Permitir acceso a la ubicación?'), findsNothing);
      expect(find.text('¿Estás en el aula 2.7?'), findsOneWidget);
      await tester.tap(find.text('Sí'));
      await tester.pumpAndSettle();
      expect(find.text('Puerta 2.7'), findsWidgets);
      expect(find.text('Puerta edificio Auxiliar'), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(DirectionsPage), findsNothing);
      expect(find.byType(InsideView), findsOneWidget);
    },
  );

  testWidgets('entrance far branch refers to ETSIIT', (tester) async {
    await openEntrance(tester, proximity: FacultyProximity.far);
    expect(find.text('Google Maps: ETSIIT'), findsOneWidget);
    expect(find.text('Google Maps: Edificio auxiliar'), findsNothing);
  });

  testWidgets('unavailable location asks for manual location', (tester) async {
    await openEntrance(tester, proximity: FacultyProximity.unavailable);
    expect(find.text('¿Dónde estás?'), findsOneWidget);
    await tester.tap(find.text('Estoy en la ETSIIT'));
    await tester.pumpAndSettle();
    expect(find.text('¿Estás en el aula 2.7?'), findsOneWidget);
  });
}
