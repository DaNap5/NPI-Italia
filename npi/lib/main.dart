import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ui/auth/language/widgets/language_selection_screen.dart';
import 'ui/home/view_models/schedule_controller.dart';
import 'ui/home/widgets/schedule_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final onboardingCompleted =
      prefs.getBool('language_onboarding_completed') ?? false;

  final scheduleController = ScheduleController();
  runApp(
    MyApp(
      controller: scheduleController,
      showLanguageOnboarding: !onboardingCompleted,
    ),
  );
}

class MyApp extends StatelessWidget {
  final ScheduleController controller;
  final bool showLanguageOnboarding;

  const MyApp({
    super.key,
    required this.controller,
    this.showLanguageOnboarding = false,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NPI Student View',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E88E5)),
        useMaterial3: true,
      ),
      home: showLanguageOnboarding
          ? const LanguageSelectionScreen()
          : ScheduleScreen(controller: controller),
    );
  }
}
