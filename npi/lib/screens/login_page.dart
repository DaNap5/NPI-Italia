import 'package:flutter/material.dart';

import '../database/local_storage.dart';
import 'user_page.dart';

// --------------------------------------------------
// PANTALLA DE INICIO DE SESIÓN
// --------------------------------------------------

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _usernameController =
      TextEditingController();

  final TextEditingController _passwordController =
      TextEditingController();

  bool _isLoading = false;

  // --------------------------------------------------
  // LIBERAR LOS CONTROLADORES
  // --------------------------------------------------

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // INICIAR SESIÓN
  // --------------------------------------------------

  Future<void> _iniciarSesion() async {
    // Comprobar que los campos son válidos.
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final username = _usernameController.text.trim();
      final password = _passwordController.text;

      // Verificar las credenciales almacenadas.
      final credencialesCorrectas =
          await LocalStorage().verificarUsuario(
        username: username,
        password: password,
      );

      if (!mounted) return;

      // Si las credenciales son incorrectas, informar al usuario.
      if (!credencialesCorrectas) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Nombre de usuario o contraseña incorrectos.',
            ),
            backgroundColor: Colors.red,
          ),
        );

        return;
      }

      // Si las credenciales son correctas, abrir el perfil.
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => UserPage(
            username: username,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Se ha producido un error al iniciar sesión.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // --------------------------------------------------
  // INTERFAZ
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Iniciar sesión'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Accede a tu cuenta',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 24),

                // Nombre de usuario.
                TextFormField(
                  controller: _usernameController,
                  keyboardType: TextInputType.text,
                  autocorrect: false,
                  decoration: const InputDecoration(
                    labelText: 'Nombre de usuario',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Introduce tu nombre de usuario';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Contraseña.
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Contraseña',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.lock),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Introduce tu contraseña';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 24),

                // Botón de inicio de sesión.
                ElevatedButton(
                  onPressed:
                      _isLoading ? null : _iniciarSesion,
                  child: _isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Entrar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}