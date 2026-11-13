import 'package:flutter/foundation.dart';
import 'package:npi/data/repositories/events_repository.dart';
import 'package:npi/data/repositories/user/user_repository.dart';
import 'package:npi/domain/models/event.dart';
import 'package:npi/ui/events/view_models/events_view_model.dart';
class DiscardedEventsViewmodel with ChangeNotifier implements EventsViewModel{

  @override
  List<Event>? get events => _events;

  bool get isLoading => _isLoading;
  Object? get error => _error;


  DiscardedEventsViewmodel();
  List<Event>? _events;
  bool _isLoading = false;
  Object? _error;
   
  @override
  bool get showBookmarks => true;

  @override
  Future<void> loadEvents() async {

    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      var _eventsRepository = EventsRepository();
      final loadedEvents = await _eventsRepository.getEvents();
      var _userRepository = UserRepository();
      var username = await _userRepository.getUserSession();
      username??="__unregistered__";
      final user = await _userRepository.obtainUserPerUsername(username);

      List<Event> filteredEvents=[];
      List<String>? discardedEventIDs = await _userRepository.getDiscardedEventIDs(username);
      if(discardedEventIDs == null){
        _events = [];
        return;
      }
      Set<String> discardedEventIDsSet = Set.from(discardedEventIDs);
      for(Event e in loadedEvents){
        if(e.date.isAfter(DateTime.now()) && discardedEventIDsSet.contains(e.id)){
          filteredEvents.add(e);
        }
      }

      final rawPreferences = user?['categorias_preferidas'];

      final preferredCategories = rawPreferences is List
          ? rawPreferences
                .whereType<String>()
                .map(_parseCategory)
                .whereType<EventCategory>()
                .toList()
          : <EventCategory>[];

      _events = _sortByPreferences(
        filteredEvents,
        preferredCategories,
      );
      
    } catch (error) {
      debugPrint(error.toString());
      _error = error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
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