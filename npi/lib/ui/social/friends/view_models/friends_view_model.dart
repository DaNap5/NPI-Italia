import 'package:flutter/foundation.dart';

import '../../../../data/repositories/friends/friends_repository.dart';

class FriendsViewModel with ChangeNotifier {
  FriendsViewModel({
    required FriendsRepository friendsRepository,
  }) : _friendsRepository = friendsRepository;

  final FriendsRepository _friendsRepository;

  List<Map<String, dynamic>> _friends = [];
  bool _isLoading = false;
  Object? _error;

  List<Map<String, dynamic>> get friends =>
      List.unmodifiable(_friends);

  bool get isLoading => _isLoading;

  Object? get error => _error;

  Future<void> loadFriends() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _friends = await _friendsRepository.getFriends();
    } catch (error) {
      _error = error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addFriend(String username) async {
    _error = null;

    try {
      await _friendsRepository.addFriend(username);
      await loadFriends();

      if (_error != null) {
        throw _error!;
      }
    } catch (error) {
      _error = error;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> removeFriend(String username) async {
    _error = null;

    try {
      await _friendsRepository.removeFriend(username);
      await loadFriends();

      if (_error != null) {
        throw _error!;
      }
    } catch (error) {
      _error = error;
      notifyListeners();
      rethrow;
    }
  }
}