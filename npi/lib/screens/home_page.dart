import 'package:flutter/material.dart';

import 'package:npi/database/user_session.dart';

import 'package:npi/screens/user_account/user_page.dart';
import 'package:npi/screens/user_account/login_page.dart';
import 'package:npi/screens/user_account/register_page.dart';

import 'package:npi/screens/schedules/main.dart';
import 'package:npi/screens/events/main.dart';
import 'package:npi/screens/orientation/main.dart';

// --------------------------------------------------
// MAIN SCREEN
// --------------------------------------------------

class HomePage extends StatelessWidget {
  final String? username;
  const HomePage({super.key, this.username});

  // --------------------------------------------------
  // LOGOUT
  // --------------------------------------------------

  Future<void> _logout(BuildContext context) async {
    await UserSession().logout();

    // Routes to welcome page
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const HomePage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isLoggedIn = username != null && username!.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text(''), // TODO: indicar un título
        actions: isLoggedIn
            ? [
                IconButton(
                  icon: const Icon(Icons.logout),
                  tooltip: 'Cerrar sesión',
                  onPressed: () => _logout(context),
                ),
              ]
            : [],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // FIRST COMPONENT
            isLoggedIn
                ? HelloLoggedIn(username: username!)
                : const HelloUnregistered(),

            const SizedBox(height: 32),

            ModulesButton(username: username),

            // LAST COMPONENT
            isLoggedIn
                ? LoggedInButtons(username: username!)
                : const UnregisteredButtons(),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------
// FIRST COMPONENTS
// --------------------------------------------------

class HelloLoggedIn extends StatelessWidget {
  final String username;
  const HelloLoggedIn({super.key, required this.username});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),

        const Icon(Icons.account_circle, size: 100),

        const SizedBox(height: 16),

        Text(
          '¡Bienvenido ${username}!',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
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

class HelloUnregistered extends StatelessWidget {
  const HelloUnregistered({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),

        Text(
          '¡Bienvenido!',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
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

// --------------------------------------------------
// BUTTONS
// --------------------------------------------------

class ModulesButton extends StatelessWidget {
  final String? username;
  const ModulesButton({super.key, required this.username});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Schedules.
        Card(
          color: Colors.red,
          child: ListTile(
            leading: const Icon(Icons.calendar_month_outlined),
            title: const Text('Horarios'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SchedulesMainPage(username: username),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 12),

        // Events.
        Card(
          color: Colors.green,
          child: ListTile(
            leading: const Icon(Icons.diversity_1),
            title: const Text('Eventos'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EventsMainPage(username: username),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 12),

        // Orientation.
        Card(
          color: Colors.blue,
          child: ListTile(
            leading: const Icon(Icons.map_outlined),
            title: const Text('Orientación'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => OrientationMainPage(username: username),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 128),
      ],
    );
  }
}

// --------------------------------------------------
// LAST COMPONENTS
// --------------------------------------------------

class LoggedInButtons extends StatelessWidget {
  final String username;
  const LoggedInButtons({super.key, required this.username});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.grey,
      child: ListTile(
        leading: const Icon(Icons.account_circle),
        title: const Text('Ver mi Perfil'),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => UserPage(username: username),
            ),
          );
        },
      ),
    );
  }
}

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

        // Botón de Login
        OutlinedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const LoginPage()),
            );
          },
          child: const Text('Iniciar sesión'),
        ),

        const SizedBox(height: 16),

        // Botón de Registro
        OutlinedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const RegisterPage()),
            );
          },
          child: const Text('Registrarse'),
        ),
      ],
    );
  }
}
