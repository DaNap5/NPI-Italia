import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:npi/data/repositories/location_repository.dart';
import 'package:npi/ui/calendar/view_models/schedule_controller.dart';
import 'package:npi/ui/calendar/widgets/schedule_screen.dart';
import 'package:npi/ui/calendar/widgets/schedule_card.dart';
import 'package:npi/ui/orientation/directions_page.dart';

import 'support/fake_location_repository.dart';

void main() {
  Future<void> openExpandedSchedule(
    WidgetTester tester, {
    String? username,
    FacultyProximity proximity = FacultyProximity.near,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ScheduleScreen(
          controller: ScheduleController(initialUsername: username),
          locationRepository: FakeLocationRepository(proximity),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('VER MÁS'));
    await tester.pumpAndSettle();
  }

  Future<void> tapItem(WidgetTester tester, String title) async {
    final item = find.text(title);
    await tester.ensureVisible(item);
    await tester.pumpAndSettle();
    await tester.tap(item);
    await tester.pumpAndSettle();
  }

  test('all five schedule events have the entrance as location', () {
    final controller = ScheduleController();
    addTearDown(controller.dispose);
    final events = [
      'L',
      'M',
      'X',
      'J',
      'V',
    ].expand(controller.getItemsForDay).where((item) => item.isEvent).toList();
    expect(events, hasLength(5));
    expect(
      events.every(
        (item) => item.location == ScheduleItem.facultyEntranceLocation,
      ),
      isTrue,
    );
  });

  testWidgets(
    'an entrance event opens real location flow and returns to schedule',
    (tester) async {
      await openExpandedSchedule(tester);
      await tapItem(tester, 'Eventos de música');
      expect(find.text('Llévame'), findsOneWidget);
      expect(find.text('Cerrar'), findsNothing);
      expect(find.text('Ubicación: Entrada principal'), findsWidgets);
      expect(find.byType(DirectionsPage), findsNothing);
      await tester.tap(find.text('Llévame'));
      await tester.pumpAndSettle();
      expect(find.byType(DirectionsPage), findsOneWidget);
      expect(find.text('¿Permitir acceso a la ubicación?'), findsNothing);
      expect(find.text('Ubicación: Entrada principal'), findsNothing);
      expect(find.text('¿Estás en el aula 2.7?'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('VER MENOS'), findsOneWidget);
    },
  );

  testWidgets('event prompt closes with Back or outside tap', (tester) async {
    await openExpandedSchedule(tester);
    await tapItem(tester, 'Eventos de música');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Llévame'), findsNothing);
    expect(find.text('VER MENOS'), findsOneWidget);
    await tapItem(tester, 'Eventos de música');
    await tester.tapAt(const Offset(8, 100));
    await tester.pumpAndSettle();
    expect(find.text('Llévame'), findsNothing);
    expect(find.byType(DirectionsPage), findsNothing);
  });

  testWidgets('the far branch from an event points to ETSIIT', (tester) async {
    await openExpandedSchedule(tester, proximity: FacultyProximity.far);
    await tapItem(tester, 'Taller de Hackathon');
    await tester.tap(find.text('Llévame'));
    await tester.pumpAndSettle();
    expect(find.text('Google Maps: ETSIIT'), findsOneWidget);
  });

  testWidgets('unavailable location keeps manual choice for an event', (
    tester,
  ) async {
    await openExpandedSchedule(tester, proximity: FacultyProximity.unavailable);
    await tapItem(tester, 'Taller de Hackathon');
    await tester.tap(find.text('Llévame'));
    await tester.pumpAndSettle();
    expect(find.text('¿Dónde estás?'), findsOneWidget);
    await tester.tap(find.text('Estoy lejos de la ETSIIT'));
    await tester.pumpAndSettle();
    expect(find.text('Google Maps: ETSIIT'), findsOneWidget);
  });

  testWidgets('a class responds to tap without advancing', (tester) async {
    await openExpandedSchedule(tester, username: 'student@example.com');
    final card = find.ancestor(
      of: find.text('NPI'),
      matching: find.byType(ScheduleCard),
    );
    expect(
      tester
          .widget<InkWell>(
            find.descendant(of: card, matching: find.byType(InkWell)),
          )
          .onTap,
      isNotNull,
    );
    await tapItem(tester, 'NPI');
    expect(find.text('Llévame'), findsNothing);
    expect(find.byType(DirectionsPage), findsNothing);
    expect(find.text('VER MENOS'), findsOneWidget);
  });
}
