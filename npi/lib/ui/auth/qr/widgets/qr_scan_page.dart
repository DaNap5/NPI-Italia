import 'package:flutter/material.dart';
import 'package:npi/domain/models/qr_scan_result.dart';
import 'package:npi/ui/auth/qr/view_models/qr_scan_view_model.dart';
import 'package:npi/ui/home/view_models/schedule_controller.dart';
import 'package:npi/ui/home/widgets/schedule_screen.dart';
import 'package:npi/ui/qr/widgets/qr_scanner_screen.dart';

class QrScanPage extends StatefulWidget {
  final Future<QrScanResult?> Function(BuildContext context)? scanQr;

  const QrScanPage({super.key, this.scanQr});

  @override
  State<QrScanPage> createState() => _QrScanPageState();
}

class _QrScanPageState extends State<QrScanPage> {
  late final QrScanViewModel _viewModel;
  bool _isScanning = false;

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
    if (_isScanning || _viewModel.isLoading) return;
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

      final username = await _viewModel.simulateScan(scanResult);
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

      final errorMessage = switch (_viewModel.state) {
        QrScanError(message: final msg) => msg,
        _ => 'No se ha podido completar el escaneo.',
      };

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessage)));
    } finally {
      if (mounted) setState(() => _isScanning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final isLoading = _isScanning || _viewModel.isLoading;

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
