import 'package:flutter/material.dart';

import '../database/local_storage.dart';
import 'login_page.dart';

// --------------------------------------------------
// PANTALLA DE REGISTRO
// --------------------------------------------------

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // Clave para validar el formulario.
  final _formKey = GlobalKey<FormState>();

  // Controladores de los campos.
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _repeatPasswordController = TextEditingController();
  final _nombreCompletoController = TextEditingController();
  final _informacionAcademicaController = TextEditingController();

  // Estado de la pantalla.
  bool _isLoading = false;

  // --------------------------------------------------
  // LIBERAR LOS CONTROLADORES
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
  // REGISTRAR USUARIO
  // --------------------------------------------------

  Future<void> _registrar() async {
    // Comprobar que todos los campos son válidos.
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Crear el objeto que gestiona el almacenamiento local.
      final storage = LocalStorage();

      // Guardar los datos del usuario.
      final registrado = await storage.registrarUsuario(
        username: _usernameController.text.trim(),
        password: _passwordController.text,
        nombreCompleto: _nombreCompletoController.text.trim(),
        informacionAcademica: _informacionAcademicaController.text.trim(),
      );

      // Comprobar que la pantalla sigue activa.
      if (!mounted) return;

      if (registrado) {
        // Mostrar mensaje de éxito.
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Usuario registrado correctamente',
            ),
          ),
        );

        // Redirigir a la pantalla de inicio de sesión.
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const LoginPage(),
          ),
        );
      } else {
        // El nombre de usuario ya está registrado.
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Este nombre de usuario ya existe',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      // Gestionar posibles errores de almacenamiento.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se ha podido completar el registro',
          ),
        ),
      );

      debugPrint('Error durante el registro: $e');
    } finally {
      // Restablecer el estado de carga.
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // --------------------------------------------------
  // CONSTRUIR LA INTERFAZ
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro'),
      ),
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
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 24),

                // --------------------------------------
                // NOMBRE DE USUARIO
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
                // CONTRASEÑA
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
                // REPETIR CONTRASEÑA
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
                // NOMBRE Y APELLIDOS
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
                // INFORMACIÓN ACADÉMICA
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
                // BOTÓN DE REGISTRO
                // --------------------------------------

                ElevatedButton(
                  onPressed: _isLoading ? null : _registrar,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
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