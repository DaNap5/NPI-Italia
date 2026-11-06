import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:npi/data/repositories/events_repository.dart';
import 'package:npi/domain/models/event.dart';
import 'package:npi/ui/events/widgets/discover_events/event_detail_screen.dart';

class _FakeEventsRepository extends EventsRepository {
  _FakeEventsRepository(this.event);

  final Event? event;

  @override
  Future<Event?> getEventById(String id) async => event;
}

void main() {
  final event = Event(
    id: 'event-123',
    title: 'Flutter Meetup',
    emoji: '💻',
    category: EventCategory.technology,
    description: 'Un encuentro para hablar de Flutter.',
    location: 'Granada',
    date: DateTime(2026, 11, 10, 18, 30),
    url: Uri.parse('https://flutter.dev'),
  );

  testWidgets('shows all event fields and its optional URL', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: EventDetailScreen(
          eventId: event.id,
          eventsRepository: _FakeEventsRepository(event),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ID: event-123'), findsOneWidget);
    expect(find.text('Flutter Meetup'), findsOneWidget);
    expect(find.text('💻'), findsOneWidget);
    expect(find.text('Categoría: technology'), findsOneWidget);
    expect(find.text('Fecha: 10/11/2026 · 18:30'), findsOneWidget);
    expect(find.text('Ubicación: Granada'), findsOneWidget);
    expect(find.text('Un encuentro para hablar de Flutter.'), findsOneWidget);
    expect(find.text('https://flutter.dev'), findsOneWidget);
  });

  testWidgets('does not show a URL section when the event has no URL', (
    tester,
  ) async {
    final eventWithoutUrl = Event(
      id: 'event-456',
      title: 'Actividad sin enlace',
      emoji: '📌',
      category: EventCategory.other,
      description: 'Una actividad sin URL.',
      location: 'Granada',
      date: DateTime(2026, 11, 11, 9),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: EventDetailScreen(
          eventId: eventWithoutUrl.id,
          eventsRepository: _FakeEventsRepository(eventWithoutUrl),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('URL'), findsNothing);
    expect(find.text('https://flutter.dev'), findsNothing);
    expect(find.text('ID: event-456'), findsOneWidget);
  });

  testWidgets('shows a not-found message when the event does not exist', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: EventDetailScreen(
          eventId: 'missing-event',
          eventsRepository: _FakeEventsRepository(null),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No se encontró el evento.'), findsOneWidget);
  });
}
