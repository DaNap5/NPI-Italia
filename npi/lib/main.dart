import 'package:flutter/material.dart';

import 'package:npi/ui/auth/language/widgets/language_selection_screen.dart';
import 'package:npi/ui/home/home_page.dart';
import 'package:npi/data/repositories/user/user_repository.dart';

void main() async {
  // Needed to user SharedPreferences before runApp()
  WidgetsFlutterBinding.ensureInitialized();

  final userRepository = UserRepository();
  final String? activeUsername = await userRepository.getUserSession();
  final isGuest = activeUsername == null &&
      await userRepository.hasGuestSession();

  runApp(
    MyApp(
      activeUsername: activeUsername,
      isGuest: isGuest,
    ),
  );
}

class MyApp extends StatelessWidget {
  final String? activeUsername;
  final bool isGuest;

  const MyApp({
    super.key,
    this.activeUsername,
    this.isGuest = false,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mi aplicación',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: activeUsername != null
          ? HomePage(username: activeUsername)
          : isGuest
              ? const HomePage()
              : const LanguageSelectionScreen(),
    );
  }
}
