import 'package:npi/domain/models/event.dart';
abstract class EventsViewModel {
  List<Event>? get events;
  Future<void> loadEvents(); 
  bool get showBookmarks;
}