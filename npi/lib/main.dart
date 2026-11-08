import 'package:flutter/material.dart';

import 'ui/timetables/view_models/schedule_controller.dart';
import 'ui/timetables/widgets/home_mockup_screen.dart';

void main() {
  final scheduleController = ScheduleController();
  runApp(MyApp(controller: scheduleController));
}

class MyApp extends StatelessWidget {
  final ScheduleController controller;

  const MyApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NPI Student View',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E88E5)),
        useMaterial3: true,
      ),
      home: HomeMockupScreen(controller: controller),
    );
  }
}
