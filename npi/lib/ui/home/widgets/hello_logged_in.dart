import 'package:flutter/material.dart';

class HelloLoggedIn extends StatelessWidget {
  final String username;

  const HelloLoggedIn({
    super.key,
    required this.username,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        const Icon(Icons.account_circle, size: 100),
        const SizedBox(height: 16),
        Text(
          '¡Bienvenido $username!',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          '¿Qué hacemos hoy?',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 20),
        ),
      ],
    );
  }
}