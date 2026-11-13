// This file manages user session inside a LOCAL database.

import 'package:shared_preferences/shared_preferences.dart';

mixin UserSession {
  static const String _sessionKey = 'user_session';
  static const String _guestSessionKey = 'guest_session';
    
  // Store the authenticated user
  Future<void> storeUserSession(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, username);
    // An authenticated session always takes precedence over guest mode.
    await prefs.remove(_guestSessionKey);
  }

  Future<void> storeGuestSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_guestSessionKey, true);
  }

  // Restore the authenticated user
  Future<String?> getUserSession() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_sessionKey);
  }

  Future<bool> hasGuestSession() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_guestSessionKey) ?? false;
  }

  // Removes the session
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    await prefs.remove(_guestSessionKey);
  }
}
