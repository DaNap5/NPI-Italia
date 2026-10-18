import 'package:flutter/material.dart';

import 'package:npi/database/user_session.dart';
import 'package:npi/screens/unregistered_page.dart';

import '../database/user_accounts.dart';

// --------------------------------------------------
// REGISTERED USER SCREEN
// --------------------------------------------------

class RegisteredPage extends StatefulWidget {
  final String username;

  const RegisteredPage({super.key, required this.username});

  @override
  State<RegisteredPage> createState() => _RegisteredPageState();
}

class _RegisteredPageState extends State<RegisteredPage> {
  late Future<Map<String, dynamic>?> _usuarioFuture;

  // --------------------------------------------------
  // RESTORE USER DATA
  // --------------------------------------------------

  @override
  void initState() {
    super.initState();

    _usuarioFuture = UserAccounts().obtainUserPerUsername(widget.username);
  }

  // --------------------------------------------------
  // RESTORE USER DATA
  // --------------------------------------------------

  Future<void> _logout() async {
    await UserSession().logout();

    if (!mounted) return;

    // Routes to welcome page
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const UnregisteredPage()),
      (route) => false,
    );
  }

  // --------------------------------------------------
  // UI
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi perfil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: _logout,
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _usuarioFuture,
        builder: (context, snapshot) {
          // While data is beign restored.
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // If an error occurs.
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'No se ha podido cargar la información del usuario.',
                textAlign: TextAlign.center,
              ),
            );
          }

          final usuario = snapshot.data;

          // If the user does not exist.
          if (usuario == null) {
            return const Center(
              child: Text(
                'No se ha encontrado la información del usuario.',
                textAlign: TextAlign.center,
              ),
            );
          }

          // Restore user data.
          final nombreUsuario = usuario['username'] as String? ?? '';

          final nombreCompleto = usuario['nombre_completo'] as String? ?? '';

          final informacionAcademica =
              usuario['informacion_academica'] as String? ?? '';

          // Show the profile.
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),

                const Icon(Icons.account_circle, size: 100),

                const SizedBox(height: 16),

                const Text(
                  '¡Bienvenido!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 8),

                Text(
                  nombreCompleto.isNotEmpty ? nombreCompleto : nombreUsuario,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 20),
                ),

                const SizedBox(height: 32),

                // Username.
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.person),
                    title: const Text('Nombre de usuario'),
                    subtitle: Text(nombreUsuario),
                  ),
                ),

                const SizedBox(height: 12),

                // Full name.
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.badge),
                    title: const Text('Nombre y apellidos'),
                    subtitle: Text(
                      nombreCompleto.isNotEmpty
                          ? nombreCompleto
                          : 'No especificado',
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Academic Information.
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.school),
                    title: const Text('Información académica'),
                    subtitle: Text(
                      informacionAcademica.isNotEmpty
                          ? informacionAcademica
                          : 'No se ha introducido información académica.',
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
