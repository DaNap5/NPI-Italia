import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:npi/ui/calendar/view_models/schedule_controller.dart';
import 'package:npi/ui/calendar/widgets/schedule_screen.dart';
import 'package:npi/ui/calendar/widgets/schedule_card.dart';
import 'package:npi/ui/orientation/directions_page.dart';

void main() {
  Future<void> openExpandedSchedule(
    WidgetTester tester, {
    String? username,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ScheduleScreen(
          controller: ScheduleController(initialUsername: username),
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
    'an entrance event opens GPS over its prompt and keeps it on dismiss',
    (tester) async {
      await openExpandedSchedule(tester);
      await tapItem(tester, 'Eventos de música');
      expect(find.text('Llévame'), findsOneWidget);
      expect(find.text('Cerrar'), findsNothing);
      expect(find.text('Ubicación: Entrada principal'), findsWidgets);
      expect(find.byType(DirectionsPage), findsNothing);
      await tester.tap(find.text('Llévame'));
      await tester.pumpAndSettle();
      expect(find.text('¿Permitir acceso a la ubicación?'), findsOneWidget);
      expect(find.text('Eventos de música'), findsWidgets);
      expect(find.byType(DirectionsPage), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Llévame'), findsOneWidget);
      await tester.tap(find.text('Llévame'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Permitir'));
      await tester.pumpAndSettle();
      expect(find.text('¿Estás en el aula 2.7?'), findsOneWidget);
      expect(find.text('¿Permitir acceso a la ubicación?'), findsNothing);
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
    await openExpandedSchedule(tester);
    await tapItem(tester, 'Taller de Hackathon');
    await tester.tap(find.text('Llévame'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Denegar'));
    await tester.pumpAndSettle();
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
