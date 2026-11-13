import 'package:flutter/material.dart';

import 'package:npi/ui/auth/qr/view_models/qr_scan_view_model.dart';
import 'package:npi/ui/calendar/view_models/schedule_controller.dart';
import 'package:npi/ui/calendar/widgets/schedule_screen.dart';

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

  Future<void> _simulateScan() async {
    try {
      final username = await _viewModel.simulateScan();
      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (context) => ScheduleScreen(
            controller: ScheduleController(initialUsername: username),
          ),
        ),
        (route) => false,
      );
    } catch (error, stackTrace) {
      debugPrint('Error al simular el escaneo de la TUI: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se ha podido completar el escaneo.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, child) {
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
                  onPressed: _viewModel.isLoading ? null : _simulateScan,
                  child: _viewModel.isLoading
                      ? const CircularProgressIndicator()
                      : const Text('Simular escaneo'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
