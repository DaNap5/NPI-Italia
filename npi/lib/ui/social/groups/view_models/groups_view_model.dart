import 'package:flutter/foundation.dart';

import '../../../../domain/models/group.dart';
import '../../../../data/repositories/friends/friends_repository.dart';
import '../../../../data/repositories/groups/groups_repository.dart';
import '../../../../data/repositories/user/user_repository.dart';

class GroupsViewModel extends ChangeNotifier {
  GroupsViewModel({
    required GroupsRepository groupsRepository,
    FriendsRepository? friendsRepository,
    UserRepository? userRepository,
    // ignore: prefer_initializing_formals
  }) : _groupsRepository = groupsRepository,
       _friendsRepository = friendsRepository ?? FriendsRepository(),
       _userRepository = userRepository ?? UserRepository();

  final UserRepository _userRepository;
  final GroupsRepository _groupsRepository;
  final FriendsRepository _friendsRepository;

  String? _currentUsername;
  String? get currentUsername => _currentUsername;

  List<Group> _groups = [];
  List<Map<String, dynamic>> _friends = [];

  bool _isLoading = false;
  bool _isLoadingFriends = false;
  bool _isCreating = false;

  final Set<String> _updatingGroups = {};

  Object? _error;

  List<Group> get groups => List.unmodifiable(_groups);
  List<Map<String, dynamic>> get friends => List.unmodifiable(_friends);

  bool get isLoading => _isLoading;
  bool get isLoadingFriends => _isLoadingFriends;
  bool get isCreating => _isCreating;

  Set<String> get updatingGroups => Set.unmodifiable(_updatingGroups);

  Object? get error => _error;

  Future<void> loadCurrentUsername() async {
    _currentUsername = await _userRepository.getUserSession();
    notifyListeners();
  }

  Future<void> loadGroups() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _groups = await _groupsRepository.getGroups();
    } catch (error) {
      _error = error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadFriends() async {
    _isLoadingFriends = true;
    _error = null;
    notifyListeners();

    try {
      _friends = await _friendsRepository.getFriends();
    } catch (error) {
      _error = error;
      rethrow;
    } finally {
      _isLoadingFriends = false;
      notifyListeners();
    }
  }

  Future<void> createGroup({
    required String name,
    required List<String> memberUsernames,
  }) async {
    if (_isCreating) return;

    _isCreating = true;
    _error = null;
    notifyListeners();

    try {
      await _groupsRepository.createGroup(
        name: name,
        memberUsernames: memberUsernames,
      );

      _groups = await _groupsRepository.getGroups();
    } catch (error) {
      _error = error;
      rethrow;
    } finally {
      _isCreating = false;
      notifyListeners();
    }
  }

  Future<void> addMembers({
    required String groupId,
    required List<String> memberUsernames,
  }) async {
    if (_updatingGroups.contains(groupId)) return;

    _updatingGroups.add(groupId);
    _error = null;
    notifyListeners();

    try {
      await _groupsRepository.addMembers(
        groupId: groupId,
        memberUsernames: memberUsernames,
      );

      _groups = await _groupsRepository.getGroups();
    } catch (error) {
      _error = error;
      rethrow;
    } finally {
      _updatingGroups.remove(groupId);
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> deleteGroup(String groupId) async {
    _error = null;
    notifyListeners();

    try {
      await _groupsRepository.deleteGroup(groupId);
      _groups = await _groupsRepository.getGroups();
    } catch (error) {
      _error = error;
      rethrow;
    } finally {
      notifyListeners();
    }
  }

  Future<void> leaveGroup(String groupId) async {
    _error = null;
    notifyListeners();

    try {
      await _groupsRepository.leaveGroup(groupId);
      _groups = await _groupsRepository.getGroups();
    } catch (error) {
      _error = error;
      rethrow;
    } finally {
      notifyListeners();
    }
  }
}
