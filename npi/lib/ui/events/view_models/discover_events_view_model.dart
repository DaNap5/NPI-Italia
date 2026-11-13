// This file implements View Model of Events Module
import 'package:flutter/foundation.dart';
import 'package:npi/ui/events/view_models/events_view_model.dart';
import '../../../data/repositories/user/user_repository.dart';
import '../../../data/repositories/events_repository.dart';
import '../../../domain/models/event.dart';

class DiscoverEventsViewModel with ChangeNotifier implements EventsViewModel{
  DiscoverEventsViewModel({
    required EventsRepository eventsRepository,
    UserRepository? userRepository,
  // ignore: prefer_initializing_formals
  }) : _eventsRepository = eventsRepository,
   _userRepository = userRepository ?? UserRepository();

  final EventsRepository _eventsRepository;
  final UserRepository _userRepository;

  List<Event> _events = [];
  bool _isLoading = false;
  bool _isLoggedIn=false;
  Object? _error;

  @override
  List<Event> get events => _events;
  bool get isLoading => _isLoading;
  Object? get error => _error;

  bool get isLoggedIn => _isLoggedIn;
  @override
  bool get showBookmarks => false;

  @override
  Future<void> loadEvents() async {
    _isLoading = true;

    String? user = await _userRepository.getUserSession();
    if(user == null || user.trim().isEmpty){
      _isLoggedIn = false;
    }else{
      _isLoggedIn = true;
    }
    _error = null;
    notifyListeners();
    try {

      final loadedEvents = await _eventsRepository.getEvents();
      final username = await UserRepository().getUserSession(); 
      if (username == null || username.trim().isEmpty) {
        // Usuario no registrado: todos los eventos por fecha.
        _events = _sortChronologically(loadedEvents);
      } else {
        // Usuario registrado: recuperar sus preferencias.
        final user = await _userRepository.obtainUserPerUsername(username);

        final rawPreferences = user?['categorias_preferidas'];

        final preferredCategories = rawPreferences is List
            ? rawPreferences
                  .whereType<String>()
                  .map(_parseCategory)
                  .whereType<EventCategory>()
                  .toList()
            : <EventCategory>[];

        List<Event> filteredEvents=[];
        List<String>? discardedEventIDs = await _userRepository.getDiscardedEventIDs(username);
        List<String>? savedEventIDs = await _userRepository.getUserEventIDs(username);

        Set<String> discardedEventIDsSet = {}; 
        if(discardedEventIDs != null){
          discardedEventIDsSet = Set.from(discardedEventIDs);
        }

        Set<String> savedEventIDsSet = {}; 
        if(savedEventIDs != null){
          savedEventIDsSet = Set.from(savedEventIDs);
        }

        for(Event e in loadedEvents){
          if(e.date.isAfter(DateTime.now()) 
            && !discardedEventIDsSet.contains(e.id)
            && !savedEventIDsSet.contains(e.id)
          )
          {
            filteredEvents.add(e);
          }
        }

        _events = _sortByPreferences(
          filteredEvents,
          preferredCategories,
        );
        _events = _events.reversed.toList();
      }
    } catch (error) {
      _error = error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void saveEvent(Event event) async {
    String? user = await _userRepository.getUserSession();
    if(user == null || user.trim().isEmpty){
      return;
    }
    _userRepository.saveUserEvent(user,event.id);
    events.remove(event);
    notifyListeners();
  }

  void discardEvent(Event event) async {
    String? user = await _userRepository.getUserSession();
    if(user == null || user.trim().isEmpty){
      return;
    }
    _userRepository.discardEvent(user,event.id);
    events.remove(event);
    notifyListeners();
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

  Future<void> resetEvents() async{
    String? username = await _userRepository.getUserSession();
    if(username == null || username.trim().isEmpty){
      return;
    } 
    _userRepository.resetEvents(username);
    await loadEvents();
  }

}
