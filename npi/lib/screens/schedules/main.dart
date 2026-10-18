import 'package:flutter/material.dart';

class SchedulesMainPage extends StatelessWidget {
  final String? username;
  const SchedulesMainPage({super.key, required this.username});

  @override
  Widget build(BuildContext context) {
    final bool isLoggedIn = username != null && username!.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Horarios')),
      body: const SizedBox.expand(),
      // TODO: Implement this window. Can use isLoggedIn like in HomePage
    );
  }
}
