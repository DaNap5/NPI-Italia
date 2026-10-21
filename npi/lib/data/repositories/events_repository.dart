// Contains mock static events list, in the future it should include the
// events we will use in the app
import '../../domain/models/event.dart';

class EventsRepository {
  const EventsRepository();

  static final List<Event> _events = [
    Event(
      id: 'event-001',
      title: 'Flutter Meetup',
      emoji: '💻',
      category: EventCategory.technology,
      description:
          'Encuentro para compartir conocimientos sobre Flutter, '
          'Dart y desarrollo de aplicaciones multiplataforma.',
      location: 'Granada, España',
      date: DateTime(2026, 11, 10, 18, 30),
      url: Uri.parse('https://flutter.dev'),
    ),
    Event(
      id: 'event-002',
      title: 'Ruta de senderismo',
      emoji: '🥾',
      category: EventCategory.sports,
      description:
          'Actividad al aire libre para descubrir nuevas rutas, '
          'disfrutar de la naturaleza y conocer a otras personas.',
      location: 'Sierra Nevada, Granada',
      date: DateTime(2026, 11, 14, 9, 0),
    ),
    Event(
      id: 'event-003',
      title: 'Concierto de música',
      emoji: '🎵',
      category: EventCategory.music,
      description:
          'Una oportunidad para disfrutar de música en directo '
          'y descubrir nuevos artistas.',
      location: 'Granada, España',
      date: DateTime(2026, 11, 20, 20, 0),
    ),
    Event(
      id: 'event-004',
      title: 'Taller de fotografía',
      emoji: '📸',
      category: EventCategory.culture,
      description:
          'Taller práctico para aprender técnicas de fotografía, '
          'composición y edición de imágenes.',
      location: 'Centro cultural de Granada',
      date: DateTime(2026, 11, 22, 11, 0),
    ),
    Event(
      id: 'event-005',
      title: 'Charla sobre inteligencia artificial',
      emoji: '🤖',
      category: EventCategory.education,
      description:
          'Introducción a las aplicaciones actuales de la '
          'inteligencia artificial y sus posibilidades de futuro.',
      location: 'Universidad de Granada',
      date: DateTime(2026, 11, 25, 17, 0),
      url: Uri.parse('https://www.ugr.es'),
    ),
  ];

  Future<List<Event>> getEvents() async {
    return List.unmodifiable(_events);
  }

  Future<Event?> getEventById(String id) async {
    for (final event in _events) {
      if (event.id == id) {
        return event;
      }
    }

    return null;
  }

  Future<List<Event>> getEventsByCategory(
    EventCategory category,
  ) async {
    return List.unmodifiable(
      _events.where((event) => event.category == category),
    );
  }
}