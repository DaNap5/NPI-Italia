// Contains mock static events list, in the future it should include the
// events we will use in the app
import 'package:flutter/material.dart';

import '../../domain/models/event.dart';

import 'dart:io';
import 'package:csv/csv.dart';

class EventsRepository {
  const EventsRepository();
  static final String csvPath = "./lib/data/services/events_services.csv";



  Future<List<Event>> getEvents() async {
    List<Event> eventsList = await readCSV();
    return List.unmodifiable(eventsList);
  }

  Future<Event?> getEventById(String id) async {
    List<Event> eventList = await readCSV();
    for (final event in eventList) {
      if (event.id == id) {
        return event;
      }
    }

    return null;
  }

  Future<List<Event>> getEventsByCategory(EventCategory category) async {
    List<Event> eventList = await readCSV();
    return List.unmodifiable(
      eventList.where((event) => event.category == category),
    );
  }

Future<List<Event>> readCSV() async {
  final file = File(csvPath);

  //Check if the file exists
  if (!await file.exists()) {

    throw FileSystemException('CSV file not found', csvPath);
  }
  try {
    //Read raw string content
    final String rawContent = await file.readAsString();
    //Parse CSV 
    final List<List<dynamic>> rows = csv.decode(rawContent);
    //Return empty list if the file has no data 
    if (rows.isEmpty) return [];

    //Skip header row and convert remaining rows to Event instances
    return rows.skip(1).map((row) => Event.fromCsvRow(row)).toList();
  } catch (e) {
    //debugPrint(e.toString());
    throw FormatException('Failed to parse CSV file at $csvPath:$e');
  }
}


}
