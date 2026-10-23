import 'package:flutter/material.dart';

import 'package:npi/ui/auth/login/widgets/login_page.dart';
import 'package:npi/ui/auth/register/widgets/register_page.dart';

class UnregisteredButtons extends StatelessWidget {
  const UnregisteredButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          '¿Quieres personalizar tu experiencia?\n¡Inicia Sesión!',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 20),
        ),

        const SizedBox(height: 16),

        OutlinedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const LoginPage(),
              ),
            );
          },
          child: const Text('Iniciar sesión'),
        ),

        const SizedBox(height: 16),

        OutlinedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const RegisterPage(),
              ),
            );
          },
          child: const Text('Registrarse'),
        ),
      ],
    );
  }
}