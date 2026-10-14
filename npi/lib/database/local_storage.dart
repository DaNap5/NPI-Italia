// En este archivo se gestiona la base de datos LOCAL donde la información
// que el usuario introduce en la página de registro.
// Es necesario ejecutar fvm flutter pub add shared_preferences para utilizar
// el paquete shared_preferences de dart.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:bcrypt/bcrypt.dart';

class LocalStorage {
  static const String _usersKey = 'usuarios';

  // Obtener todos los usuarios almacenados.
  Future<List<Map<String, dynamic>>> _getUsers() async {
    final prefs = await SharedPreferences.getInstance();

    final String? data = prefs.getString(_usersKey);

    if (data == null) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(data);

    return decoded
        .map((user) => Map<String, dynamic>.from(user))
        .toList();
  }

  // Guardar la lista de usuarios.
  Future<void> _saveUsers(
    List<Map<String, dynamic>> users,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _usersKey,
      jsonEncode(users),
    );
  }

  // Registrar un usuario nuevo.
  Future<bool> registrarUsuario({
    required String username,
    required String password,
    required String nombreCompleto,
    required String informacionAcademica,
  }) async {
    final users = await _getUsers();

    // Comprobar si el usuario ya existe.
    final existe = users.any(
      (user) =>
          (user['username'] as String).toLowerCase() ==
          username.trim().toLowerCase(),
    );

    if (existe) {
      return false;
    }

    // Guardar un hash de la contraseña.
    final passwordHash = BCrypt.hashpw(
      password,
      BCrypt.gensalt(),
    );

    users.add({
      'username': username.trim(),
      'password_hash': passwordHash,
      'nombre_completo': nombreCompleto.trim(),
      'informacion_academica': informacionAcademica.trim(),
    });

    await _saveUsers(users);

    return true;
  }

  // Comprobar las credenciales.
  Future<bool> verificarUsuario({
    required String username,
    required String password,
  }) async {
    final users = await _getUsers();

    for (final user in users) {
      if ((user['username'] as String).toLowerCase() ==
          username.trim().toLowerCase()) {
        return BCrypt.checkpw(
          password,
          user['password_hash'] as String,
        );
      }
    }

    return false;
  }

  // Recupera los datos del usuario username de la lista de usuarios almacenados
  // Si no lo encuentra devuelve null.
  Future<Map<String, dynamic>?> obtenerUsuarioPorUsername(
  String username,
) async {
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