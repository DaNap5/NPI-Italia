import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../friends/friends_repository.dart';
import '../user/user_repository.dart';

class GroupsRepository {
  GroupsRepository({
    UserRepository? userRepository,
    FriendsRepository? friendsRepository,
  }) : _userRepository = userRepository ?? UserRepository(),
       _friendsRepository = friendsRepository ?? FriendsRepository();

  final UserRepository _userRepository;
  final FriendsRepository _friendsRepository;

  static const String _groupsKey = 'user_groups';

  Future<String> _getCurrentUsername() async {
    final username = await _userRepository.getUserSession();

    if (username == null || username.trim().isEmpty) {
      throw StateError(
        'Debes iniciar sesión para gestionar grupos.',
      );
    }

    return username.trim();
  }

  bool _sameUsername(String a, String b) =>
      a.trim().toLowerCase() == b.trim().toLowerCase();

  Future<List<Map<String, dynamic>>> _readGroups() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_groupsKey);

    if (data == null) return [];

    final decoded = jsonDecode(data) as List<dynamic>;

    return decoded
        .map(
          (item) => Map<String, dynamic>.from(item as Map),
        )
        .toList();
  }

  Future<void> _saveGroups(
    List<Map<String, dynamic>> groups,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _groupsKey,
      jsonEncode(groups),
    );
  }

  /// Devuelve los grupos creados por el usuario actual
  /// o en los que participa.
  Future<List<Map<String, dynamic>>> getGroups() async {
    final currentUsername = await _getCurrentUsername();
    final groups = await _readGroups();

    return groups.where((group) {
      final creator = group['creator'];
      final members = group['members'];

      final isCreator =
          creator is String &&
          _sameUsername(creator, currentUsername);

      final isMember =
          members is List &&
          members.any(
            (member) =>
                member is String &&
                _sameUsername(member, currentUsername),
          );

      return isCreator || isMember;
    }).toList();
  }

  /// Crea un grupo con el usuario actual y al menos un amigo.
  Future<void> createGroup({
    required String name,
    required List<String> memberUsernames,
  }) async {
    final currentUsername = await _getCurrentUsername();
    final trimmedName = name.trim();

    if (trimmedName.isEmpty) {
      throw ArgumentError(
        'El nombre del grupo no puede estar vacío.',
      );
    }

    final selectedMembers = memberUsernames
        .map((username) => username.trim())
        .where((username) => username.isNotEmpty)
        .toSet()
        .toList();

    if (selectedMembers.isEmpty) {
      throw ArgumentError(
        'Debes seleccionar al menos un amigo.',
      );
    }

    final friends = await _friendsRepository.getFriends();

    final friendUsernames = friends
        .map((friend) => friend['username'])
        .whereType<String>()
        .toSet();

    for (final username in selectedMembers) {
      final isFriend = friendUsernames.any(
        (friendUsername) =>
            _sameUsername(friendUsername, username),
      );

      if (!isFriend) {
        throw ArgumentError(
          '$username no está en tu lista de amigos.',
        );
      }
    }

    final groups = await _readGroups();

    final duplicateName = groups.any((group) {
      final creator = group['creator'];
      final groupName = group['name'];

      return creator is String &&
          groupName is String &&
          _sameUsername(creator, currentUsername) &&
          groupName.trim().toLowerCase() ==
              trimmedName.toLowerCase();
    });

    if (duplicateName) {
      throw ArgumentError(
        'Ya tienes un grupo con ese nombre.',
      );
    }

    final members = <String>[currentUsername];

    for (final username in selectedMembers) {
      if (!members.any(
        (member) => _sameUsername(member, username),
      )) {
        members.add(username);
      }
    }

    groups.add({
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'name': trimmedName,
      'creator': currentUsername,
      'members': members,
    });

    await _saveGroups(groups);
  }

  /// Permite al creador añadir amigos a un grupo existente.
  Future<void> addMembers({
    required String groupId,
    required List<String> memberUsernames,
  }) async {
    final currentUsername = await _getCurrentUsername();
    final groups = await _readGroups();

    final groupIndex = groups.indexWhere(
      (group) => group['id']?.toString() == groupId,
    );

    if (groupIndex == -1) {
      throw ArgumentError('No se ha encontrado el grupo.');
    }

    final group = groups[groupIndex];
    final creator = group['creator'];

    if (creator is! String ||
        !_sameUsername(creator, currentUsername)) {
      throw StateError(
        'Solo el creador puede añadir integrantes.',
      );
    }

    final members = List<String>.from(
      (group['members'] as List<dynamic>)
          .whereType<String>(),
    );

    final selectedMembers = memberUsernames
        .map((username) => username.trim())
        .where((username) => username.isNotEmpty)
        .toSet()
        .toList();

    if (selectedMembers.isEmpty) {
      throw ArgumentError(
        'Selecciona al menos un amigo para añadir.',
      );
    }

    final friends = await _friendsRepository.getFriends();

    final friendUsernames = friends
        .map((friend) => friend['username'])
        .whereType<String>()
        .toSet();

    for (final username in selectedMembers) {
      final isFriend = friendUsernames.any(
        (friendUsername) =>
            _sameUsername(friendUsername, username),
      );

      if (!isFriend) {
        throw ArgumentError(
          '$username no está en tu lista de amigos.',
        );
      }
    }

    for (final username in selectedMembers) {
      final alreadyMember = members.any(
        (member) => _sameUsername(member, username),
      );

      if (!alreadyMember) {
        members.add(username);
      }
    }

    group['members'] = members;

    await _saveGroups(groups);
  }

  Future<void> deleteGroup(String groupId) async {
    final currentUsername = await _getCurrentUsername();
    final groups = await _readGroups();

    final groupIndex = groups.indexWhere(
      (group) => group['id']?.toString() == groupId,
    );

    if (groupIndex == -1) {
      throw ArgumentError('No se ha encontrado el grupo.');
    }

    final group = groups[groupIndex];
    final creator = group['creator'];

    if (creator is! String ||
        !_sameUsername(creator, currentUsername)) {
      throw StateError('Solo el creador puede eliminar el grupo.');
    }

    groups.removeAt(groupIndex);
    await _saveGroups(groups);
  }

  Future<void> leaveGroup(String groupId) async {
    final currentUsername = await _getCurrentUsername();
    final groups = await _readGroups();

    final groupIndex = groups.indexWhere(
      (group) => group['id']?.toString() == groupId,
    );

    if (groupIndex == -1) {
      throw ArgumentError('No se ha encontrado el grupo.');
    }

    final group = groups[groupIndex];
    final creator = group['creator'];

    if (creator is! String) {
      throw StateError('El grupo no tiene un creador válido.');
    }

    final members = List<String>.from(
      (group['members'] as List? ?? []).whereType<String>(),
    );

    final isMember = members.any(
      (member) => _sameUsername(member, currentUsername),
    );

    if (!isMember) {
      throw StateError('No perteneces a este grupo.');
    }

    // Si sale el creador, se elimina el grupo completo.
    if (_sameUsername(creator, currentUsername)) {
      groups.removeAt(groupIndex);
      await _saveGroups(groups);
      return;
    }

    // Si sale otro integrante, lo quitamos de la lista.
    members.removeWhere(
      (member) => _sameUsername(member, currentUsername),
    );

    // Si solo queda el creador, el grupo se elimina.
    if (members.length <= 1 &&
        members.any((member) => _sameUsername(member, creator))) {
      groups.removeAt(groupIndex);
    } else {
      group['members'] = members;
    }

    await _saveGroups(groups);
  }
}