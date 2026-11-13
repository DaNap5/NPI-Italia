import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:npi/data/repositories/events_repository.dart';
import 'package:npi/data/repositories/user/user_repository.dart';
import 'package:npi/domain/models/event.dart';
import 'package:npi/ui/home/view_models/schedule_controller.dart';
import 'package:npi/ui/home/widgets/schedule_card.dart';
import 'package:npi/ui/home/widgets/schedule_screen.dart';
import 'package:npi/ui/orientation/directions_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

const username = 'student@example.com';
const savedEventId = 'event-001';
const deleteTooltip = 'Eliminar evento 💻 Flutter Meetup';

class FakeEventsRepository extends EventsRepository {
  const FakeEventsRepository();

  @override
  Future<Event?> getEventById(String id) async {
    if (id != savedEventId) return null;
    return Event(
      id: savedEventId,
      title: 'Flutter Meetup',
      emoji: '💻',
      category: EventCategory.technology,
      description: 'Meetup',
      location: 'Granada, España',
      date: DateTime(2026, 11, 10, 18, 30),
    );
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<ScheduleController> openSchedule(
    WidgetTester tester, {
    bool withSavedEvent = false,
    bool registered = true,
    WidgetBuilder? eventsPageBuilder,
  }) async {
    if (withSavedEvent) {
      await UserRepository().saveUserEvent(username, savedEventId);
    }
    final controller = ScheduleController(
      initialUsername: registered ? username : null,
      eventsRepository: const FakeEventsRepository(),
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: ScheduleScreen(
          controller: controller,
          eventsPageBuilder: eventsPageBuilder,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return controller;
  }

  testWidgets('only saved events show a labelled delete button', (
    tester,
  ) async {
    final controller = await openSchedule(tester, withSavedEvent: true);
    controller.selectDay('L');
    await tester.pumpAndSettle();
    expect(find.byTooltip(deleteTooltip), findsOneWidget);
    await tester.tap(find.text('VER MÁS'));
    await tester.pumpAndSettle();

    expect(find.byTooltip(deleteTooltip), findsOneWidget);
    final savedCard = find.ancestor(
      of: find.textContaining('Flutter Meetup'),
      matching: find.byType(ScheduleCard),
    );
    expect(
      find.descendant(
        of: savedCard,
        matching: find.byIcon(Icons.delete_outline),
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<InkWell>(
            find.ancestor(
              of: find.textContaining('Flutter Meetup'),
              matching: find.byType(InkWell),
            ),
          )
          .onLongPress,
      isNull,
    );
    final classCard = find.ancestor(
      of: find.text('NPI'),
      matching: find.byType(ScheduleCard),
    );
    expect(
      find.descendant(
        of: classCard,
        matching: find.byIcon(Icons.delete_outline),
      ),
      findsNothing,
    );
  });

  testWidgets('guest sample events have no delete button', (tester) async {
    await openSchedule(tester, registered: false);
    await tester.tap(find.text('VER MÁS'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.delete_outline), findsNothing);
  });

  testWidgets('delete button cancels or removes without opening directions', (
    tester,
  ) async {
    final controller = await openSchedule(tester, withSavedEvent: true);
    await tester.tap(find.text('VER MÁS'));
    await tester.pumpAndSettle();

    expect(
      controller.getItemsForDay('L').where((item) => item.isSavedEvent),
      hasLength(1),
    );
    expect(find.byTooltip(deleteTooltip), findsOneWidget);

    await tester.ensureVisible(find.byTooltip(deleteTooltip));
    await tester.tap(find.byTooltip(deleteTooltip));
    await tester.pumpAndSettle();
    expect(find.text('Eliminar evento'), findsOneWidget);
    expect(find.byType(DirectionsPage), findsNothing);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.byTooltip(deleteTooltip), findsOneWidget);
    expect(
      await UserRepository().getUserEventIDs(username),
      contains(savedEventId),
    );

    await tester.tap(find.byTooltip(deleteTooltip));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    expect(find.byTooltip(deleteTooltip), findsNothing);
    expect(
      controller.getItemsForDay('L').where((item) => item.isSavedEvent),
      isEmpty,
    );
    expect(await UserRepository().getUserEventIDs(username), isEmpty);
    expect(find.byType(DirectionsPage), findsNothing);
  });

  testWidgets('returning from events refreshes saved schedule items', (
    tester,
  ) async {
    final controller = await openSchedule(
      tester,
      eventsPageBuilder: (_) =>
          const Scaffold(body: Text('Events placeholder')),
    );
    expect(
      controller.getItemsForDay('L').where((item) => item.isSavedEvent),
      isEmpty,
    );

    await tester.tap(find.text('Explorar eventos'));
    await tester.pumpAndSettle();
    await UserRepository().saveUserEvent(username, savedEventId);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(
      controller.getItemsForDay('L').where((item) => item.isSavedEvent),
      hasLength(1),
    );
  });
}
