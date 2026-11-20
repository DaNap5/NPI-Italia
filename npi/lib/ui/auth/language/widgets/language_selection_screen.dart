import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:npi/ui/auth/language/view_models/language_selection_view_model.dart';
import 'package:npi/ui/auth/selection/widgets/auth_selection_screen.dart';

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  static const String onboardingCompletedKey = 'language_onboarding_completed';
  late final LanguageSelectionViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = LanguageSelectionViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _handleLanguageTap(String language) async {
    if (_viewModel.selectLanguage(language)) {
      await _navigateToNextScreen();
    } else {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('El idioma "$language" aún no está implementado.'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Theme.of(context).colorScheme.error,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _navigateToNextScreen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(onboardingCompletedKey, true);
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (context) => const AuthSelectionScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: colorScheme.surface,
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 64.0, bottom: 32.0),
                  child: Text(
                    'Idioma',
                    style: textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    children: [
                      for (final language in _viewModel.languages) ...[
                        _LanguageListItem(
                          languageName: language,
                          isEnabled: LanguageSelectionViewModel
                              .supportedLanguages
                              .contains(language),
                          onTap: () => _handleLanguageTap(language),
                        ),
                        if (language != _viewModel.languages.last)
                          const SizedBox(height: 8),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LanguageListItem extends StatelessWidget {
  const _LanguageListItem({
    required this.languageName,
    required this.isEnabled,
    required this.onTap,
  });

  final String languageName;
  final bool isEnabled;
  final VoidCallback onTap;

  String get _flag => switch (languageName) {
    'Español' => '🇪🇸',
    'Italiano' => '🇮🇹',
    'Inglés' => '🇬🇧',
    _ => '🏳️',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 24.0,
        vertical: 8.0,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      tileColor: isEnabled ? const Color(0xFF0D47A1) : const Color(0xFFBBDEFB),
      leading: Text(_flag, style: const TextStyle(fontSize: 28)),
      title: Text(
        languageName,
        style: textTheme.bodyLarge?.copyWith(
          fontWeight: isEnabled ? FontWeight.bold : FontWeight.normal,
          color: isEnabled ? Colors.white : const Color(0xFF0D47A1),
        ),
      ),
    );
  }
}
