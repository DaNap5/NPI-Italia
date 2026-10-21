import 'package:flutter/material.dart';
import 'package:npi/domain/models/event.dart';
import 'package:npi/ui/auth/register/view_models/register_view_model.dart';
import 'package:npi/ui/home/home_page.dart';
import 'package:npi/ui/auth/register/widgets/category_preferences.dart';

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

  // ViewModel.
  late final RegisterViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = RegisterViewModel();
  }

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

    _viewModel.dispose();

    super.dispose();
  }

  // --------------------------------------------------
  // USER REGISTRATION
  // --------------------------------------------------

  Future<void> _registrar() async {
    // Validate the form fields.
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Delegate registration to the ViewModel.
    final resultado = await _viewModel.register(
      username: _usernameController.text.trim(),
      password: _passwordController.text,
      nombreCompleto: _nombreCompletoController.text.trim(),
      informacionAcademica:
          _informacionAcademicaController.text.trim(),
    );

    if (!mounted) return;

    switch (resultado) {
      case RegisterResult.success:
        final username = _usernameController.text.trim();

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => HomePage(username: username),
          ),
          (route) => false,
        );
        break;

      case RegisterResult.usernameExists:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Este nombre de usuario ya existe'),
          ),
        );
        break;

      case RegisterResult.preferencesRequired:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Selecciona al menos una categoría de interés',
            ),
          ),
        );
        break;

      case RegisterResult.error:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No se ha podido completar el registro',
            ),
          ),
        );
        break;
    }
  }

  // --------------------------------------------------
  // CATEGORIES METHODS
  // --------------------------------------------------
  

  // Adds or removes a category.
  void _alternateCategory(
    EventCategory categoria,
    bool seleccionada,
  ) {
    _viewModel.toggleCategory(categoria, seleccionada);
  }

  // Changes the order of the selected categories.
  void _reorderCategories(int oldIndex, int newIndex) {
    _viewModel.reorderCategories(oldIndex, newIndex);
  }

  // --------------------------------------------------
  // UI BUILDING
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, child) {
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

                    // USERNAME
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

                    // PASSWORD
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

                    // REPEAT PASSWORD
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

                    // NAME AND SURNAMES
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

                    // ACADEMIC INFORMATION
                    TextFormField(
                      controller: _informacionAcademicaController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Información académica',
                        hintText:
                            'Introduce tu formación, estudios, cursos...',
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

                    // CATEGORY PREFERENCES
                    CategoryPreferences(
                      availableCategories: _viewModel.availableCategories,
                      preferredCategories: _viewModel.preferredCategories,
                      preferencesError: _viewModel.preferencesError,
                      onCategorySelected: _alternateCategory,
                      onReorder: _reorderCategories,
                    ),

                    const SizedBox(height: 24),

                    // REGISTER BUTTON
                    ElevatedButton(
                      onPressed:
                          _viewModel.isLoading ? null : _registrar,
                      child: _viewModel.isLoading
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
      },
    );
  }
}