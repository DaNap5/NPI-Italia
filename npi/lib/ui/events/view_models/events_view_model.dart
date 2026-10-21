// This file implements View Model of Events Module
import 'package:flutter/foundation.dart';

import '../../../data/repositories/events_repository.dart';
import '../../../domain/models/event.dart';

class EventsViewModel extends ChangeNotifier {
  EventsViewModel({
    required EventsRepository eventsRepository,
  }) : _eventsRepository = eventsRepository;

  final EventsRepository _eventsRepository;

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
      _events = await _eventsRepository.getEvents();
    } catch (error) {
      _error = error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}