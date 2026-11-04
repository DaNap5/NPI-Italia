// This file implements View Model of Events Module
import 'package:flutter/foundation.dart';
import 'package:npi/data/repositories/user/user_events.dart';
import 'package:npi/ui/events/view_models/events_view_model.dart';
import '../../../data/repositories/user/user_repository.dart';
import '../../../data/repositories/events_repository.dart';
import '../../../domain/models/event.dart';

class MyEventsViewModel with ChangeNotifier implements EventsViewModel{
  MyEventsViewModel({
    required EventsRepository eventsRepository,
    UserRepository? userRepository,
  // ignore: prefer_initializing_formals
  }) : _eventsRepository = eventsRepository,
   _userRepository = userRepository ?? UserRepository();

  final EventsRepository _eventsRepository;
  final UserRepository _userRepository;

  List<Event>? _userEvents;
  bool _isLoading = false;
  Object? _error;

  @override
  bool get showBookmarks => false;

  @override
  List<Event>? get events => _userEvents;
  bool get isLoading => _isLoading;
  Object? get error => _error;

  @override
  Future<void> loadEvents() async{
    await loadActiveUserEvents();
    List<Event>? unsortedList = _userEvents;
    if(unsortedList == null) return;
    _userEvents = _sortChronologically(unsortedList);
  }

  Future<void> loadActiveUserEvents() async{
    
    _userEvents = await getActiveUserEvents();
  }

  Future<List<Event>?> getActiveUserEvents() async{
    _isLoading = true;
    notifyListeners();

    String? username = await _userRepository.getUserSession();

    List<Event>? userEvents= await getUserEvents(username); 
    

    _isLoading = false;
    notifyListeners();

    return userEvents;
  }

  Future<List<Event>?> getUserEvents(String? username) async{
    if (username == null || username.trim().isEmpty) return null;

    final Set<String>? userEvents = (await _userRepository.getUserEventIDs(username))?.toSet();
    if(userEvents == null){
      return [];
    }
    List<Event> events = await _eventsRepository.getEvents();
    List<Event> aux = events.where((element) => userEvents.contains(element.id)).toList();
    return aux;

  }

  List<Event> _sortChronologically(List<Event> events) {
    final sortedEvents = List<Event>.of(events);

    sortedEvents.sort((a, b) => a.date.compareTo(b.date));

    return sortedEvents;
  }
}