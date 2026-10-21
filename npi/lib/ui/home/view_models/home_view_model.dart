import 'package:flutter/foundation.dart';
import 'package:npi/data/repositories/user_session.dart';

class HomeViewModel extends ChangeNotifier {
  final UserSession _userSession;

  HomeViewModel({
    UserSession? userSession,
  }) : _userSession = userSession ?? UserSession();

  bool _isLoggingOut = false;

  bool get isLoggingOut => _isLoggingOut;

  Future<bool> logout() async {
    if (_isLoggingOut) return false;

    _isLoggingOut = true;
    notifyListeners();

    try {
      await _userSession.logout();
      return true;
    } catch (error, stackTrace) {
      debugPrint('Error al cerrar sesión: $error');
      debugPrintStack(stackTrace: stackTrace);

      return false;
    } finally {
      _isLoggingOut = false;
      notifyListeners();
    }
  }
}