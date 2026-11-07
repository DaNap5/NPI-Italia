import 'package:flutter/material.dart';

class SchedulesMainPage extends StatelessWidget {
  final String? username;
  const SchedulesMainPage({super.key, required this.username});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Horarios')),
      body: const SizedBox.expand(),
    );
  }
}
