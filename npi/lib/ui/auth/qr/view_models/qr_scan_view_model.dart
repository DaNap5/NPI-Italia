import 'package:flutter/foundation.dart';

import 'package:npi/data/repositories/user/user_repository.dart';

class QrScanViewModel extends ChangeNotifier {
  final UserRepository _userRepository;

  QrScanViewModel({
    UserRepository? userRepository,
  }) : _userRepository = userRepository ?? UserRepository();

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  // This mock keeps the persistence boundary identical to a future real QR scanner.
  Future<String> simulateScan() async {
    if (_isLoading) {
      throw StateError('Ya hay un escaneo en curso.');
    }

    _isLoading = true;
    notifyListeners();

    try {
      const username = 'usuario_tui';
      await _userRepository.storeUserSession(username);
      return username;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
