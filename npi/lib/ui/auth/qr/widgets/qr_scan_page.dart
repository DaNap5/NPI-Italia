import 'package:flutter/material.dart';
import 'package:npi/domain/models/qr_scan_result.dart';
import 'package:npi/ui/auth/qr/view_models/qr_scan_view_model.dart';
import 'package:npi/ui/calendar/view_models/schedule_controller.dart';
import 'package:npi/ui/calendar/widgets/schedule_screen.dart';
import 'package:npi/ui/qr/widgets/qr_scanner_screen.dart';

class QrScanPage extends StatefulWidget {
  const QrScanPage({super.key});

  @override
  State<QrScanPage> createState() => _QrScanPageState();
}

class _QrScanPageState extends State<QrScanPage> {
  late final QrScanViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = QrScanViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _onStartScanPressed() async {
    // 1. La Vista abre la pantalla de cámara y espera el resultado
    final scanResult = await Navigator.of(context).push<QrScanResult>(
      MaterialPageRoute<QrScanResult>(
        builder: (_) => const QrScannerScreen(),
      ),
    );

    if (!mounted) return;

    // Si el usuario cerró la cámara con el botón "Atrás", no mostramos error
    if (scanResult == null) return;

    // 2. Delegamos la lógica de negocio y persistencia al ViewModel
    try {
      final username = await _viewModel.simulateScan(scanResult);
      if (!mounted) return;

      // 3. Navegamos a la pantalla principal limpiando el historial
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

      final errorMessage = switch (_viewModel.state) {
        QrScanError(message: final msg) => msg,
        _ => 'No se ha podido completar el escaneo.',
      };

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final isLoading = _viewModel.isLoading;

        return Scaffold(
          appBar: AppBar(title: const Text('Escanear TUI')),
          body: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.qr_code_2, size: 180),
                const SizedBox(height: 24),
                const Text(
                  'Apunta la cámara al código QR de la TUI.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                FilledButton(
                  onPressed: isLoading ? null : _onStartScanPressed,
                  child: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Escanear QR'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}