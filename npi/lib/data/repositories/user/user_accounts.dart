// This file manages user information inside a LOCAL database.
// It is necesary to execute fvm flutter pub add shared_preferences
// in order to use the Dart shared_preferences package.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:bcrypt/bcrypt.dart';

mixin UserAccounts {
  static const String _usersKey = 'usuarios';

  // Get all the stored users.
  Future<List<Map<String, dynamic>>> _getUsers() async {
    final prefs = await SharedPreferences.getInstance();

    final String? data = prefs.getString(_usersKey);

    if (data == null) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(data);

    return decoded.map((user) => Map<String, dynamic>.from(user)).toList();
  }

  // Save the user list.
  Future<void> _saveUsers(List<Map<String, dynamic>> users) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_usersKey, jsonEncode(users));
  }

  // Register a new user.
  Future<bool> registerUser({
    required String username,
    required String password,
    required String nombreCompleto,
    required String informacionAcademica,
    required List<String> categoriasPreferidas,
  }) async {
    final users = await _getUsers();

    // Checks if the user exists.
    final exist = users.any(
      (user) =>
          (user['username'] as String).toLowerCase() ==
          username.trim().toLowerCase(),
    );

    if (exist) {
      return false;
    }

    // Guardar un hash de la contraseña.
    final passwordHash = BCrypt.hashpw(password, BCrypt.gensalt());

    users.add({
      'username': username.trim(),
      'password_hash': passwordHash,
      'nombre_completo': nombreCompleto.trim(),
      'informacion_academica': informacionAcademica.trim(),
      'categorias_preferidas': categoriasPreferidas,
    });

    await _saveUsers(users);

    return true;
  }

  // Check credentials.
  Future<bool> verifyUser({
    required String username,
    required String password,
  }) async {
    final users = await _getUsers();

    for (final user in users) {
      if ((user['username'] as String).toLowerCase() ==
          username.trim().toLowerCase()) {
        return BCrypt.checkpw(password, user['password_hash'] as String);
      }
    }

    return false;
  }

  // Restores user data from username from the list of stored users
  // If user is not found returns null.
  Future<Map<String, dynamic>?> obtainUserPerUsername(String username) async {
    final users = await _getUsers();

    for (final user in users) {
      if ((user['username'] as String).toLowerCase() ==
          username.trim().toLowerCase()) {
        return user;
      }
    }

    return null;
  }
}
