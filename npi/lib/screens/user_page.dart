import 'package:flutter/material.dart';

import '../database/local_storage.dart';

// --------------------------------------------------
// PANTALLA DEL USUARIO REGISTRADO
// --------------------------------------------------

class UserPage extends StatefulWidget {
  final String username;

  const UserPage({
    super.key,
    required this.username,
  });

  @override
  State<UserPage> createState() => _UserPageState();
}

class _UserPageState extends State<UserPage> {
  late Future<Map<String, dynamic>?> _usuarioFuture;

  // --------------------------------------------------
  // RECUPERAR LOS DATOS DEL USUARIO
  // --------------------------------------------------

  @override
  void initState() {
    super.initState();

    _usuarioFuture = LocalStorage()
        .obtenerUsuarioPorUsername(widget.username);
  }

  // --------------------------------------------------
  // INTERFAZ
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi perfil'),
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _usuarioFuture,
        builder: (context, snapshot) {
          // Mientras se recuperan los datos.
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Si se produce un error.
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'No se ha podido cargar la información del usuario.',
                textAlign: TextAlign.center,
              ),
            );
          }

          final usuario = snapshot.data;

          // Si no se encuentra el usuario.
          if (usuario == null) {
            return const Center(
              child: Text(
                'No se ha encontrado la información del usuario.',
                textAlign: TextAlign.center,
              ),
            );
          }

          // Recuperar los datos del perfil.
          final nombreUsuario =
              usuario['username'] as String? ?? '';

          final nombreCompleto =
              usuario['nombre_completo'] as String? ?? '';

          final informacionAcademica =
              usuario['informacion_academica'] as String? ?? '';

          // Mostrar el perfil.
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),

                const Icon(
                  Icons.account_circle,
                  size: 100,
                ),

                const SizedBox(height: 16),

                const Text(
                  '¡Bienvenido!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  nombreCompleto.isNotEmpty
                      ? nombreCompleto
                      : nombreUsuario,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                  ),
                ),

                const SizedBox(height: 32),

                // Nombre de usuario.
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.person),
                    title: const Text('Nombre de usuario'),
                    subtitle: Text(nombreUsuario),
                  ),
                ),

                const SizedBox(height: 12),

                // Nombre completo.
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

                // Información académica.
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