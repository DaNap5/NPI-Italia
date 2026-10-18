import 'package:flutter/material.dart';

class OrientationMainPage extends StatelessWidget {
  final String? username;
  const OrientationMainPage({super.key, required this.username});

  @override
  Widget build(BuildContext context) {
    final bool isLoggedIn = username != null && username!.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Orientación')),
      body: const SizedBox.expand(),
      // TODO: Implement this window. Can use isLoggedIn like in HomePage
    );
  }
}
