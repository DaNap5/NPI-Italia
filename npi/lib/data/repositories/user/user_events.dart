import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

mixin UserEvents on ChangeNotifier {
  static const String _userEventKey = "user_events";
  static const String _discardedEventKey = "discarded_events";

  // --- Eventos Guardados ---

  Future<List<String>?> getUserEventIDs(String username) async {
    final Map<String, List<String>> events = await _getAllUserEvents();
    final eventList = events[username];
    return eventList;
  }

  Future<void> saveUserEvent(String username, String eventID) async {
    final Map<String, List<String>> events = await _getAllUserEvents();

    if (events[username] == null) {
      events[username] = [];
    }

    events[username]!.add(eventID);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userEventKey, jsonEncode(events));
    notifyListeners();
  }

  Future<void> removeUserEvent(String username, String eventID) async {
    final Map<String, List<String>> events = await _getAllUserEvents();
    bool? erased = events[username]?.remove(eventID);
    if (erased == null || erased == false) {
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userEventKey, jsonEncode(events));
    notifyListeners();
  }

  Future<Map<String,List<String>>> _getAllUserEvents() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_userEventKey);
    if (data == null) {
      return {};
    }
    Map<String, dynamic> decoded = jsonDecode(data);
    return decoded.map(
      (key, value) => MapEntry(key, List<String>.from(value)),
    );
  }

  // --- Eventos Descartados ---

  Future<List<String>?> getDiscardedEventIDs(String username) async {
    final Map<String, List<String>> events = await _getAllDiscardedEvents();
    final eventList = events[username];
    return eventList;
  }

  Future<void> discardEvent(String username, String eventID) async {
    final Map<String, List<String>> events = await _getAllDiscardedEvents();

    if (events[username] == null) {
      events[username] = [];
    }

    events[username]!.add(eventID);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_discardedEventKey, jsonEncode(events));
  }

  Future<void> restoreEvent(String username, String eventID) async {
    final Map<String, List<String>> events = await _getAllDiscardedEvents();
    bool? erased = events[username]?.remove(eventID);
    if (erased == null || erased == false) {
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_discardedEventKey, jsonEncode(events));
  }

  Future<Map<String,List<String>>> _getAllDiscardedEvents() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_discardedEventKey);
    if (data == null) {
      return {};
    }
    Map<String, dynamic> decoded = jsonDecode(data);
    return decoded.map(
      (key, value) => MapEntry(key, List<String>.from(value)),
    );
  }

  void resetEvents(String username) async{
    final prefs = await SharedPreferences.getInstance();
    final Map<String,List<String>> userEvents = await _getAllUserEvents();
    final Map<String,List<String>> discardedEvents = await _getAllDiscardedEvents();

    userEvents[username]?.clear();
    discardedEvents[username]?.clear();
    await prefs.setString(_userEventKey,jsonEncode(userEvents));
    await prefs.setString(_discardedEventKey, jsonEncode(discardedEvents));
    notifyListeners();
  }
}