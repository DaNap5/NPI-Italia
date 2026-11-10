import 'package:flutter/foundation.dart';

class LanguageSelectionViewModel extends ChangeNotifier {
  // Only Spanish is functional in the current prototype.
  static const supportedLanguages = <String>['Español'];
  static const availableLanguages = <String>[
    'Español',
    'Italiano',
    'Inglés',
  ];

  String? _selectedLanguage = supportedLanguages.first;

  List<String> get languages => availableLanguages;
  String? get selectedLanguage => _selectedLanguage;
  bool get canContinue => _selectedLanguage != null;

  bool selectLanguage(String language) {
    if (!supportedLanguages.contains(language)) {
      return false;
    }

    _selectedLanguage = language;
    notifyListeners();
    return true;
  }
}
