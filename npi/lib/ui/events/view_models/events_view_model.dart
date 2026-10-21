// This file implements View Model of Events Module
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/repositories/user_accounts.dart';
import '../../../data/repositories/user_session.dart';
import '../../../data/repositories/events_repository.dart';
import '../../../domain/models/event.dart';

class EventsViewModel with ChangeNotifier {
  EventsViewModel({
    required EventsRepository eventsRepository,
    UserAccounts? userAccounts,
  }) : _eventsRepository = eventsRepository,
   _userAccounts = userAccounts ?? UserAccounts();

  final EventsRepository _eventsRepository;
  final UserAccounts _userAccounts;

  List<Event> _events = [];
  bool _isLoading = false;
  Object? _error;

  List<Event> get events => _events;
  bool get isLoading => _isLoading;
  Object? get error => _error;

  Future<void> loadEvents() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final loadedEvents = await _eventsRepository.getEvents();
      final username = await UserSession().getUserSession(); 
      if (username == null || username.trim().isEmpty) {
        // Usuario no registrado: todos los eventos por fecha.
        _events = _sortChronologically(loadedEvents);
      } else {
        // Usuario registrado: recuperar sus preferencias.
        final user = await _userAccounts.obtainUserPerUsername(username);

        final rawPreferences = user?['categorias_preferidas'];

        final preferredCategories = rawPreferences is List
            ? rawPreferences
                  .whereType<String>()
                  .map(_parseCategory)
                  .whereType<EventCategory>()
                  .toList()
            : <EventCategory>[];

        _events = _sortByPreferences(
          loadedEvents,
          preferredCategories,
        );
      }
    } catch (error) {
      _error = error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Event> _sortChronologically(List<Event> events) {
    final sortedEvents = List<Event>.of(events);

    sortedEvents.sort((a, b) => a.date.compareTo(b.date));

    return sortedEvents;
  }

  List<Event> _sortByPreferences(
    List<Event> events,
    List<EventCategory> preferredCategories,
  ) {
    final sortedEvents = <Event>[];

    // Elimina posibles preferencias duplicadas sin alterar su orden.
    final uniquePreferences = preferredCategories;

    // Eventos de categorías preferidas.
    for (final category in uniquePreferences) {
      final categoryEvents = events
          .where((event) => event.category == category)
          .toList();

      categoryEvents.sort((a, b) => a.date.compareTo(b.date));

      sortedEvents.addAll(categoryEvents);
    }

    // Eventos de categorías que no son preferidas.
    final remainingEvents = events
        .where((event) => !uniquePreferences.contains(event.category))
        .toList();

    remainingEvents.sort((a, b) => a.date.compareTo(b.date));

    sortedEvents.addAll(remainingEvents);

    return sortedEvents;
  }

   EventCategory? _parseCategory(String value) {
    final normalized = value.trim().toLowerCase();

    // Primero intenta encontrar el nombre del enum.
    for (final category in EventCategory.values) {
      if (category.name.toLowerCase() == normalized) {
        return category;
      }
    }

    // Compatibilidad con etiquetas en español.
    const aliases = <String, EventCategory>{
      'tecnologia': EventCategory.technology,
      'deportes': EventCategory.sports,
      'deporte': EventCategory.sports,
      'musica': EventCategory.music,
      'cultura': EventCategory.culture,
      'educacion': EventCategory.education,
      'eventos sociales': EventCategory.socialevents,
      'eventos_sociales': EventCategory.socialevents,
      'otros': EventCategory.other,
    };

    return aliases[normalized];
  }
}