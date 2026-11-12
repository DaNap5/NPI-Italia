import 'package:flutter/material.dart';

import 'package:npi/ui/auth/login/view_models/login_view_model.dart';
import 'package:npi/ui/auth/login/widgets/login_form.dart';
import 'package:npi/ui/calendar/view_models/schedule_controller.dart';
import 'package:npi/ui/calendar/widgets/schedule_screen.dart';

// --------------------------------------------------
// LOGIN SCREEN
// --------------------------------------------------

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  late final LoginViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = LoginViewModel();
  }

  // --------------------------------------------------
  // DISPOSE
  // --------------------------------------------------

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _viewModel.dispose();

    super.dispose();
  }

  // --------------------------------------------------
  // LOGIN
  // --------------------------------------------------

  Future<void> _iniciarSesion() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final email = _emailController.text.trim();

    final resultado = await _viewModel.login(
      email: email,
      password: _passwordController.text,
    );

    if (!mounted) return;

    switch (resultado) {
      case LoginResult.success:
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => ScheduleScreen(
              controller: ScheduleController(initialUsername: email),
            ),
          ),
          (route) => false,
        );
        break;

      case LoginResult.invalidCredentials:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Correo institucional o contraseña incorrectos.'),
            backgroundColor: Colors.red,
          ),
        );
        break;

      case LoginResult.error:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Se ha producido un error al iniciar sesión.'),
          ),
        );
        break;
    }
  }

  // --------------------------------------------------
  // UI
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(title: const Text('Iniciar sesión')),
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: LoginForm(
                formKey: _formKey,
                emailController: _emailController,
                passwordController: _passwordController,
                isLoading: _viewModel.isLoading,
                onSubmit: _iniciarSesion,
              ),
            ),
          ),
        );
      },
    );
  }
}
