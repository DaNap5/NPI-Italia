// This file manages user session inside a LOCAL database.

import 'package:shared_preferences/shared_preferences.dart';

mixin UserSession {
  static const String _sessionKey = 'user_session';
    
  // Store the authenticated user
  Future<void> storeUserSession(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, username);
  }

  // Restore the authenticated user
  Future<String?> getUserSession() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_sessionKey);
  }

  // Removes the session
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }
}
