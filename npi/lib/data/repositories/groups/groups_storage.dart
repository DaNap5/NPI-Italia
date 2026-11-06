import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../domain/models/group.dart';
import '../user/user_repository.dart';

class GroupsStorage {
  static const String _groupsKey = 'user_groups';

  final UserRepository _userRepository = UserRepository();

  Future<String?> getCurrentUsername() async {
    return await _userRepository.getUserSession();
  }

  bool sameUsername(String a, String b) {
    return a.trim() == b.trim();
  }

  Future<List<Group>> readGroups() async {
    final prefs = await SharedPreferences.getInstance();
    final groupsJson = prefs.getString(_groupsKey);

    if (groupsJson == null || groupsJson.isEmpty) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(groupsJson);

    return decoded
        .map((group) => Group.fromJson(
              Map<String, dynamic>.from(group),
            ))
        .toList();
  }

  Future<void> saveGroups(List<Group> groups) async {
    final prefs = await SharedPreferences.getInstance();

    final groupsJson = jsonEncode(
      groups.map((group) => group.toJson()).toList(),
    );

    await prefs.setString(_groupsKey, groupsJson);
  }
}