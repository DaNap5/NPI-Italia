import 'package:flutter/foundation.dart';

import 'package:npi/data/repositories/user_accounts.dart';
import 'package:npi/data/repositories/user_session.dart';

enum LoginResult {
  success,
  invalidCredentials,
  error,
}

class LoginViewModel extends ChangeNotifier {
  final UserAccounts _userAccounts;
  final UserSession _userSession;

  LoginViewModel({
    UserAccounts? userAccounts,
    UserSession? userSession,
  })  : _userAccounts = userAccounts ?? UserAccounts(),
        _userSession = userSession ?? UserSession();

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  Future<LoginResult> login({
    required String username,
    required String password,
  }) async {
    if (_isLoading) {
      return LoginResult.error;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final credentialsCorrect = await _userAccounts.verifyUser(
        username: username.trim(),
        password: password,
      );

      if (!credentialsCorrect) {
        return LoginResult.invalidCredentials;
      }

      await _userSession.storeUserSession(username.trim());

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