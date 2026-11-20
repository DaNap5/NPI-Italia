import 'package:flutter/foundation.dart';

import 'package:npi/data/repositories/user/user_repository.dart';

class AuthSelectionViewModel extends ChangeNotifier {
  final UserRepository _userRepository;

  AuthSelectionViewModel({UserRepository? userRepository})
    : _userRepository = userRepository ?? UserRepository();

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  /// The mock accepts any nonblank QR text as the local username.
  Future<String> signInWithQr(String text) async {
    final username = text.trim();
    if (username.isEmpty) throw ArgumentError.value(text, 'text');
    if (_isLoading) throw StateError('An access operation is already running.');

    _isLoading = true;
    notifyListeners();
    try {
      await _userRepository.storeUserSession(username);
      return username;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Guest mode is persisted so it survives app restarts without becoming an authenticated session.
  Future<void> continueAsGuest() async {
    if (_isLoading) return;

    _isLoading = true;
    notifyListeners();

    try {
      await _userRepository.storeGuestSession();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
