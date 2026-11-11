import 'package:flutter/foundation.dart';

import 'package:npi/data/repositories/user/user_repository.dart';

enum LoginResult {
  success,
  invalidCredentials,
  error,
}

class LoginViewModel extends ChangeNotifier {
  final UserRepository _userRepository;

  LoginViewModel({
    UserRepository? userRepository,
  })  : _userRepository = userRepository ?? UserRepository();

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  Future<LoginResult> login({
    required String email,
    required String password,
  }) async {
    if (_isLoading) {
      return LoginResult.error;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final credentialsCorrect = await _userRepository.verifyUser(
        username: email.trim(),
        password: password,
      );

      if (!credentialsCorrect) {
        return LoginResult.invalidCredentials;
      }

      await _userRepository.storeUserSession(email.trim());

      return LoginResult.success;
    } catch (error, stackTrace) {
      debugPrint('Error al iniciar sesión: $error');
      debugPrintStack(stackTrace: stackTrace);

      return LoginResult.error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}