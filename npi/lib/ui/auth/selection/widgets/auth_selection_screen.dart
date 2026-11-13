import 'package:flutter/material.dart';

import 'package:npi/ui/auth/selection/view_models/auth_selection_view_model.dart';
import 'package:npi/ui/auth/login/widgets/login_page.dart';
import 'package:npi/ui/auth/qr/widgets/qr_scan_page.dart';
import 'package:npi/ui/calendar/view_models/schedule_controller.dart';
import 'package:npi/ui/calendar/widgets/schedule_screen.dart';

class AuthSelectionScreen extends StatefulWidget {
  const AuthSelectionScreen({super.key});

  @override
  State<AuthSelectionScreen> createState() => _AuthSelectionScreenState();
}

class _AuthSelectionScreenState extends State<AuthSelectionScreen> {
  late final AuthSelectionViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = AuthSelectionViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _continueAsGuest() async {
    try {
      await _viewModel.continueAsGuest();
    } catch (error, stackTrace) {
      debugPrint('Error al guardar la sesión de invitado: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se ha podido continuar como invitado.'),
        ),
      );
      return;
    }

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (context) => ScheduleScreen(controller: ScheduleController()),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(title: const Text('Iniciar sesión')),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 32),
                  Text(
                    'Inicia sesión',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 48),
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (context) => const QrScanPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const Text('Puedo escanear la TUI'),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (context) => const LoginPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.person),
                    label: const Text('Tengo correo y contraseña'),
                  ),
                  const Spacer(),
                  OutlinedButton(
                    onPressed: _viewModel.isLoading ? null : _continueAsGuest,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                    ),
                    child: const Text('Continuar sin credenciales'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
