import 'package:flutter/material.dart';

import 'package:npi/domain/models/qr_scan_result.dart';
import 'package:npi/ui/auth/login/widgets/login_page.dart';
import 'package:npi/ui/auth/qr/view_models/qr_scan_view_model.dart';
import 'package:npi/ui/auth/selection/view_models/auth_selection_view_model.dart';
import 'package:npi/ui/home/view_models/schedule_controller.dart';
import 'package:npi/ui/home/widgets/schedule_screen.dart';
import 'package:npi/ui/qr/widgets/qr_scanner_screen.dart';

class AuthSelectionScreen extends StatefulWidget {
  final Future<QrScanResult?> Function(BuildContext context)? scanQr;

  const AuthSelectionScreen({super.key, this.scanQr});

  @override
  State<AuthSelectionScreen> createState() => _AuthSelectionScreenState();
}

class _AuthSelectionScreenState extends State<AuthSelectionScreen> {
  late final AuthSelectionViewModel _viewModel;
  late final QrScanViewModel _qrScanViewModel;
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    _viewModel = AuthSelectionViewModel();
    _qrScanViewModel = QrScanViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    _qrScanViewModel.dispose();
    super.dispose();
  }

  Future<void> _scanTui() async {
    if (_isScanning || _qrScanViewModel.isLoading || _viewModel.isLoading) {
      return;
    }

    setState(() => _isScanning = true);
    try {
      final scanResult =
          await (widget.scanQr?.call(context) ??
              Navigator.of(context).push<QrScanResult>(
                MaterialPageRoute<QrScanResult>(
                  builder: (_) => const QrScannerScreen(),
                ),
              ));
      if (!mounted || scanResult == null) return;

      final username = await _qrScanViewModel.simulateScan(scanResult);
      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => ScheduleScreen(
            controller: ScheduleController(initialUsername: username),
          ),
        ),
        (route) => false,
      );
    } catch (error, stackTrace) {
      debugPrint('Error al procesar el escaneo de la TUI: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;

      final errorMessage = switch (_qrScanViewModel.state) {
        QrScanError(message: final msg) => msg,
        _ => 'No se ha podido completar el escaneo.',
      };

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessage)));
    } finally {
      if (mounted) setState(() => _isScanning = false);
    }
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
    return ListenableBuilder(
      listenable: Listenable.merge([_viewModel, _qrScanViewModel]),
      builder: (context, child) {
        final isBusy =
            _viewModel.isLoading || _isScanning || _qrScanViewModel.isLoading;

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
                    onPressed: isBusy ? null : _scanTui,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(76),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                      textStyle: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    icon: (_isScanning || _qrScanViewModel.isLoading)
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.qr_code_scanner),
                    label: const Text('Puedo escanear la TUI'),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: isBusy
                        ? null
                        : () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (context) => const LoginPage(),
                              ),
                            );
                          },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(76),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                      textStyle: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    icon: const Icon(Icons.person),
                    label: const Text('Tengo correo y contraseña'),
                  ),
                  const Spacer(),
                  OutlinedButton(
                    onPressed: isBusy ? null : _continueAsGuest,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                      minimumSize: const Size.fromHeight(68),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      textStyle: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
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
