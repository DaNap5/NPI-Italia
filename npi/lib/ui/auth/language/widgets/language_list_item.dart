import 'package:flutter/material.dart';

class LanguageListItem extends StatelessWidget {
  const LanguageListItem({
    super.key,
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
