import 'package:csv/csv.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart';

import '../../domain/models/event.dart';

class EventsRepository {
  const EventsRepository();

  static const String assetPath = 'assets/expanded_events.csv';

  Future<List<Event>> getEvents() async {
    final List<Event> eventsList = await readCSV();
    return List.unmodifiable(eventsList);
  }

  Future<Event?> getEventById(String id) async {
    final List<Event> eventList = await readCSV();
    for (final event in eventList) {
      if (event.id == id) {
        return event;
      }
    }
    return null;
  }

  Future<List<Event>> getEventsByCategory(EventCategory category) async {
    final List<Event> eventList = await readCSV();
    return List.unmodifiable(
      eventList.where((event) => event.category == category),
    );
  }

  Future<List<Event>> readCSV() async {
    try {
      // Read raw string content
      final String rawContent = await rootBundle.loadString(assetPath);
      // Parse CSV
      final List<List<dynamic>> rows = Csv().decode(rawContent);
      // Return empty list if the file has no data
      if (rows.isEmpty) return [];

      // Skip header row and convert remaining rows to Event instances
      return rows.skip(1).map((row) => Event.fromCsvRow(row)).toList();
    } catch (e) {
      debugPrint(e.toString());
      throw FormatException('Failed to parse CSV file at $assetPath: $e');
    }
  }
}
