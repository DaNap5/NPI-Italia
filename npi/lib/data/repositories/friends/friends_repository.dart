import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../user/user_repository.dart';

class FriendsRepository {
  FriendsRepository({
    UserRepository? userRepository,
  }) : _userRepository = userRepository ?? UserRepository();

  final UserRepository _userRepository;

  static const String _friendshipsKey = 'friend_relationships';

  // Obtiene todas las relaciones almacenadas.
  Future<List<Map<String, dynamic>>> _getRelationships() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_friendshipsKey);

    if (data == null) {
      return [];
    }

    final decoded = jsonDecode(data) as List<dynamic>;

    return decoded
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  // Guarda las relaciones.
  Future<void> _saveRelationships(
    List<Map<String, dynamic>> relationships,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _friendshipsKey,
      jsonEncode(relationships),
    );
  }

  // Recupera el nombre de usuario de la sesión actual.
  Future<String> _getCurrentUsername() async {
    final username = await _userRepository.getUserSession();

    if (username == null || username.trim().isEmpty) {
      throw StateError('Debes iniciar sesión para gestionar tus amigos.');
    }

    return username.trim();
  }

  // Compara nombres de usuario sin distinguir mayúsculas.
  bool _sameUsername(String a, String b) {
    return a.trim().toLowerCase() == b.trim().toLowerCase();
  }

  // Devuelve los datos públicos de un usuario.
  // No incluye la contraseña ni su hash.
  Map<String, dynamic> _publicUserData(
    Map<String, dynamic> user,
  ) {
    return {
      'username': user['username'],
      'nombre_completo': user['nombre_completo'],
      'informacion_academica': user['informacion_academica'],
    };
  }

  // Obtiene los amigos del usuario que tiene la sesión iniciada.
  Future<List<Map<String, dynamic>>> getFriends() async {
    final currentUsername = await _getCurrentUsername();
    final relationships = await _getRelationships();

    final friendUsernames = relationships
        .where(
          (relationship) =>
              relationship['usuario'] is String &&
              relationship['amigo'] is String &&
              _sameUsername(
                relationship['usuario'] as String,
                currentUsername,
              ),
        )
        .map((relationship) => relationship['amigo'] as String)
        .toList();

    final friends = <Map<String, dynamic>>[];

    for (final username in friendUsernames) {
      final user = await _userRepository.obtainUserPerUsername(username);

      if (user != null) {
        friends.add(_publicUserData(user));
      }
    }

    return friends;
  }

  // Añade un usuario a la lista de amigos.
  Future<void> addFriend(String username) async {
    final currentUsername = await _getCurrentUsername();
    final targetUsername = username.trim();

    if (targetUsername.isEmpty) {
      throw ArgumentError('Introduce un nombre de usuario.');
    }

    if (_sameUsername(currentUsername, targetUsername)) {
      throw ArgumentError('No puedes añadirte a ti mismo.');
    }

    final user = await _userRepository.obtainUserPerUsername(
      targetUsername,
    );

    if (user == null) {
      throw ArgumentError('No existe ningún usuario con ese nombre.');
    }

    final registeredUsername = user['username'] as String;
    final relationships = await _getRelationships();

    final alreadyExists = relationships.any(
      (relationship) =>
          relationship['usuario'] is String &&
          relationship['amigo'] is String &&
          _sameUsername(
            relationship['usuario'] as String,
            currentUsername,
          ) &&
          _sameUsername(
            relationship['amigo'] as String,
            registeredUsername,
          ),
    );

    if (alreadyExists) {
      throw ArgumentError('Este usuario ya está en tu lista de amigos.');
    }

    relationships.add({
      'usuario': currentUsername,
      'amigo': registeredUsername,
    });

    await _saveRelationships(relationships);
  }

  // Elimina un usuario de la lista de amigos.
  Future<void> removeFriend(String username) async {
    final currentUsername = await _getCurrentUsername();
    final targetUsername = username.trim();

    final relationships = await _getRelationships();

    final updatedRelationships = relationships.where((relationship) {
      final owner = relationship['usuario'];
      final friend = relationship['amigo'];

      if (owner is! String || friend is! String) {
        return true;
      }

      final isRelationshipToRemove =
          _sameUsername(owner, currentUsername) &&
          _sameUsername(friend, targetUsername);

      return !isRelationshipToRemove;
    }).toList();

    await _saveRelationships(updatedRelationships);
  }
}