import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:npi/domain/models/event.dart';
mixin UserEvents {
  static final String _eventKey = "user_events";

  Future<List<String>?> getUserEventIDs(String username) async{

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
    await prefs.setString(_eventKey, jsonEncode(events));
  }

  Future<void> removeUserEvent(String username, String eventID) async {
    final Map<String, List<String>> events = await _getAllUserEvents();
    bool? erased = events[username]?.remove(eventID);
    if( erased == null || erased == false){ //Do not update json, more efficient
      return;
    }
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_eventKey, jsonEncode(events));
  }

  Future<bool> isEventSaved(Event event) async{

    //TODO implement
    return false;
  }


  Future<Map<String,List<String>>> _getAllUserEvents() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_eventKey);
    if(data == null){
      return {};
    }
    Map<String,dynamic> decoded = jsonDecode(data);
    return decoded.map(
      (key, value) => MapEntry(key, List<String>.from(value)),
    );
  }

}