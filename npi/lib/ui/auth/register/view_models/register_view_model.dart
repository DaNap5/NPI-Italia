// View Model for Register Page

import 'package:flutter/foundation.dart';

import 'package:npi/data/repositories/user_accounts.dart';
import 'package:npi/data/repositories/user_session.dart';
import 'package:npi/domain/models/event.dart';

enum RegisterResult {
  success,
  usernameExists,
  preferencesRequired,
  error,
}

class RegisterViewModel extends ChangeNotifier {
  final UserAccounts _userAccounts;
  final UserSession _userSession;

  RegisterViewModel({
    UserAccounts? userAccounts,
    UserSession? userSession,
  })  : _userAccounts = userAccounts ?? UserAccounts(),
        _userSession = userSession ?? UserSession();

  // Registration state.
  bool _isLoading = false;
  bool _preferencesError = false;

  bool get isLoading => _isLoading;

  bool get preferencesError => _preferencesError;

  // Available event categories.
  List<EventCategory> get availableCategories => EventCategory.values;

  // Selected categories, ordered by priority.
  final List<EventCategory> _preferredCategories = [];

  List<EventCategory> get preferredCategories =>
      List.unmodifiable(_preferredCategories);

  // Adds or removes a preferred category.
  void toggleCategory(EventCategory category, bool selected) {
    if (selected) {
      if (!_preferredCategories.contains(category)) {
        _preferredCategories.add(category);
      }
    } else {
      _preferredCategories.remove(category);
    }

    _preferencesError = false;

    notifyListeners();
  }

  // Changes the priority of the selected categories.
  void reorderCategories(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }

    if (oldIndex < 0 ||
        oldIndex >= _preferredCategories.length ||
        newIndex < 0 ||
        newIndex >= _preferredCategories.length) {
      return;
    }

    final category = _preferredCategories.removeAt(oldIndex);
    _preferredCategories.insert(newIndex, category);

    notifyListeners();
  }

  // Validates the category preferences.
  bool _validatePreferences() {
    _preferencesError = _preferredCategories.isEmpty;

    notifyListeners();

    return !_preferencesError;
  }

  // Registers the user and starts the session.
  Future<RegisterResult> register({
    required String username,
    required String password,
    required String nombreCompleto,
    required String informacionAcademica,
  }) async {
    if (_isLoading) {
      return RegisterResult.error;
    }

    if (!_validatePreferences()) {
      return RegisterResult.preferencesRequired;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final registered = await _userAccounts.registerUser(
        username: username.trim(),
        password: password,
        nombreCompleto: nombreCompleto.trim(),
        informacionAcademica: informacionAcademica.trim(),
        categoriasPreferidas: _preferredCategories
            .map((category) => category.name)
            .toList(),
      );

      if (!registered) {
        return RegisterResult.usernameExists;
      }

      await _userSession.storeUserSession(username.trim());

      return RegisterResult.success;
    } catch (error, stackTrace) {
      debugPrint('Error during registration: $error');
      debugPrintStack(stackTrace: stackTrace);

      return RegisterResult.error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}