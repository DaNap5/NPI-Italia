import 'dart:async';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../domain/models/qr_scan_result.dart';

class QrScanningService {
  late final MobileScannerController _controller;
  final _scanController = StreamController<QrScanResult>.broadcast();
  bool _isProcessing = false;

  QrScanningService() {
    _controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      facing: CameraFacing.back,
      formats: [BarcodeFormat.qrCode],
      returnImage: false, // Ahorra memoria en Android al no devolver la imagen completa
    );
  }

  /// Exponemos el controlador de la cámara
  MobileScannerController get controller => _controller;

  /// Stream para escuchar los resultados decodificados
  Stream<QrScanResult> get onQrScanned => _scanController.stream;

  /// Método llamado cada vez que la cámara detecta algo
  void onDetect(BarcodeCapture capture) {
    if (_isProcessing) return;

    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw != null && raw.isNotEmpty) {
        _isProcessing = true;
        
        // Emitimos el resultado al Stream
        _scanController.add(QrScanResult(rawValue: raw));

        // Evitamos múltiples lecturas del mismo código en milisegundos
        Future.delayed(const Duration(seconds: 2), () {
          _isProcessing = false;
        });
        break;
      }
    }
  }

  /// Inicia el escáner
  Future<void> start() async {
    await _controller.start();
  }

  /// Detiene el escáner
  Future<void> stop() async {
    await _controller.stop();
  }

  /// Enciende/Apaga el flash
  Future<void> toggleTorch() async {
    await _controller.toggleTorch();
  }

  /// Cambia entre cámara frontal y trasera
  Future<void> switchCamera() async {
    await _controller.switchCamera();
  }

  /// Libera los recursos
  void dispose() {
    _scanController.close();
    _controller.dispose();
  }
}