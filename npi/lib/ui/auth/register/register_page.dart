import 'package:flutter/material.dart';

import 'package:npi/data/repositories/user_accounts.dart';
import 'package:npi/data/repositories/user_session.dart';

import 'package:npi/ui/home/home_page.dart';

// --------------------------------------------------
// REGISTRATION SCREEN
// --------------------------------------------------

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // Key to validate the form.
  final _formKey = GlobalKey<FormState>();

  // fields' controllers.
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _repeatPasswordController = TextEditingController();
  final _nombreCompletoController = TextEditingController();
  final _informacionAcademicaController = TextEditingController();

  // Screen state.
  bool _isLoading = false;

  // --------------------------------------------------
  // FREE THE CONTROLLERS
  // --------------------------------------------------

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _repeatPasswordController.dispose();
    _nombreCompletoController.dispose();
    _informacionAcademicaController.dispose();

    super.dispose();
  }

  // --------------------------------------------------
  // USER REGISTRATION
  // --------------------------------------------------

  Future<void> _registrar() async {
    // Check all the fields are valid.
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Create the object shich manages local storage.
      final storage = UserAccounts();

      // Save user data.
      final registrado = await storage.registerUser(
        username: _usernameController.text.trim(),
        password: _passwordController.text,
        nombreCompleto: _nombreCompletoController.text.trim(),
        informacionAcademica: _informacionAcademicaController.text.trim(),
      );

      // Check if the screen is active.
      if (!mounted) return;

      if (registrado) {
        // Show success message.
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Usuario registrado correctamente')),
        );

        final String username = _usernameController.text.trim();

        // Stores the session
        UserSession().storeUserSession(username);

        // To user screen.
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => HomePage(username: username)),
          (routes) => false,
        );
      } else {
        // The username corresponds to another user.
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Este nombre de usuario ya existe')),
        );
      }
    } catch (e) {
      if (!mounted) return;

      // Manage posible errors scenarios.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se ha podido completar el registro')),
      );

      debugPrint('Error durante el registro: $e');
    } finally {
      // Restore charging state.
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // --------------------------------------------------
  // UI BUILDING
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registro')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 32),

                const Text(
                  'Crea tu cuenta',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 24),

                // --------------------------------------
                // USERNAME
                // --------------------------------------
                TextFormField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre de usuario',
                    border: OutlineInputBorder(),
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Introduce un nombre de usuario';
                    }

                    if (value.trim().length < 3) {
                      return 'Debe tener al menos 3 caracteres';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // --------------------------------------
                // PASSWORD
                // --------------------------------------
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Contraseña',
                    border: OutlineInputBorder(),
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Introduce una contraseña';
                    }

                    if (value.length < 8) {
                      return 'Debe tener al menos 8 caracteres';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // --------------------------------------
                // REPEAT PASSWORD
                // --------------------------------------
                TextFormField(
                  controller: _repeatPasswordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Repetir contraseña',
                    border: OutlineInputBorder(),
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Repite la contraseña';
                    }

                    if (value != _passwordController.text) {
                      return 'Las contraseñas no coinciden';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // --------------------------------------
                // NAME AND SURNAMES
                // --------------------------------------
                TextFormField(
                  controller: _nombreCompletoController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre y apellidos',
                    border: OutlineInputBorder(),
                  ),
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Introduce tu nombre y apellidos';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 24),

                // --------------------------------------
                // ACADEMIC INFORMATION
                // --------------------------------------
                TextFormField(
                  controller: _informacionAcademicaController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Información académica',
                    hintText: 'Introduce tu formación, estudios, cursos...',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Debes introducir tu información académica';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 24),

                // --------------------------------------
                // REGISTER BUTTON
                // --------------------------------------
                ElevatedButton(
                  onPressed: _isLoading ? null : _registrar,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Crear cuenta'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}