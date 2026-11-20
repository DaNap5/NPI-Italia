import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../data/repositories/qr_scanning_repository.dart';
import '../../../data/services/qr_scanning_service.dart';
import '../view_models/qr_scanner_viewmodel.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen>
    with WidgetsBindingObserver {
  late final QrScannerViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    final service = QrScanningService();
    final repository = QrScanningRepositoryImpl(service);
    _viewModel = QrScannerViewModel(repository: repository);

    // Escuchamos cambios de estado para reaccionar al éxito (navegación)
    _viewModel.addListener(_onStateChanged);
  }

  void _onStateChanged() {
    if (_viewModel.state case QrScannerSuccess(result: final qrResult)) {
      // Eliminamos el listener antes de navegar para evitar llamadas duplicadas
      _viewModel.removeListener(_onStateChanged);
      if (mounted) {
        Navigator.of(context).pop(qrResult);
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _viewModel.handleLifecycleState(state);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _viewModel.removeListener(_onStateChanged);
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final currentState = _viewModel.state;

        // Extraemos el estado del flash de forma segura usando pattern matching
        final bool isFlashOn = switch (currentState) {
          QrScannerScanning(isFlashOn: final flash) => flash,
          _ => false,
        };

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            foregroundColor: Colors.white,
            title: const Text('Escanear QR'),
            actions: [
              IconButton(
                icon: Icon(isFlashOn ? Icons.flash_on : Icons.flash_off),
                onPressed: _viewModel.toggleFlash,
              ),
              IconButton(
                icon: const Icon(Icons.cameraswitch),
                onPressed: _viewModel.switchCamera,
              ),
            ],
          ),
          body: switch (currentState) {
            QrScannerInitializing() => const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
            QrScannerScanning() || QrScannerSuccess() => LayoutBuilder(
              builder: (context, constraints) {
                final double scanAreaSize = constraints.maxWidth * 0.7;
                final Rect scanWindow = Rect.fromCenter(
                  center: Offset(
                    constraints.maxWidth / 2,
                    constraints.maxHeight / 2,
                  ),
                  width: scanAreaSize,
                  height: scanAreaSize,
                );

                return Stack(
                  children: [
                    MobileScanner(
                      controller: _viewModel.cameraController,
                      scanWindow: scanWindow,
                      onDetect: _viewModel.onDetect,
                    ),
                    CustomPaint(
                      size: Size(constraints.maxWidth, constraints.maxHeight),
                      painter: _ScannerOverlayPainter(scanWindow: scanWindow),
                    ),
                    Positioned(
                      top: scanWindow.bottom + 24,
                      left: 0,
                      right: 0,
                      child: const Text(
                        'Coloca el código QR dentro del recuadro',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          },
        );
      },
    );
  }
}

class _ScannerOverlayPainter extends CustomPainter {
  final Rect scanWindow;

  _ScannerOverlayPainter({required this.scanWindow});

  @override
  void paint(Canvas canvas, Size size) {
    final backgroundPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final cutoutPath = Path()
      ..addRRect(
        RRect.fromRectAndRadius(scanWindow, const Radius.circular(16)),
      );

    final overlayPath = Path.combine(
      PathOperation.difference,
      backgroundPath,
      cutoutPath,
    );

    final backgroundPaint = Paint()
      ..color = Colors.black.withOpacity(0.6)
      ..style = PaintingStyle.fill;

    canvas.drawPath(overlayPath, backgroundPaint);

    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    const double cornerLength = 28.0;
    const double radius = 16.0;

    final path = Path();

    // Esquina superior izquierda
    path.moveTo(scanWindow.left, scanWindow.top + cornerLength);
    path.lineTo(scanWindow.left, scanWindow.top + radius);
    path.arcToPoint(
      Offset(scanWindow.left + radius, scanWindow.top),
      radius: const Radius.circular(radius),
    );
    path.lineTo(scanWindow.left + cornerLength, scanWindow.top);

    // Esquina superior derecha
    path.moveTo(scanWindow.right - cornerLength, scanWindow.top);
    path.lineTo(scanWindow.right - radius, scanWindow.top);
    path.arcToPoint(
      Offset(scanWindow.right, scanWindow.top + radius),
      radius: const Radius.circular(radius),
    );
    path.lineTo(scanWindow.right, scanWindow.top + cornerLength);

    // Esquina inferior derecha
    path.moveTo(scanWindow.right, scanWindow.bottom - cornerLength);
    path.lineTo(scanWindow.right, scanWindow.bottom - radius);
    path.arcToPoint(
      Offset(scanWindow.right - radius, scanWindow.bottom),
      radius: const Radius.circular(radius),
    );
    path.lineTo(scanWindow.right - cornerLength, scanWindow.bottom);

    // Esquina inferior izquierda
    path.moveTo(scanWindow.left + cornerLength, scanWindow.bottom);
    path.lineTo(scanWindow.left + radius, scanWindow.bottom);
    path.arcToPoint(
      Offset(scanWindow.left, scanWindow.bottom - radius),
      radius: const Radius.circular(radius),
    );
    path.lineTo(scanWindow.left, scanWindow.bottom - cornerLength);

    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _ScannerOverlayPainter oldDelegate) {
    return oldDelegate.scanWindow != scanWindow;
  }
}
