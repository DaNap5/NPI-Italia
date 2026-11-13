import 'package:mobile_scanner/mobile_scanner.dart';
import '../../domain/models/qr_scan_result.dart';
import '../services/qr_scanning_service.dart';

/// Interfaz para el repositorio de escaneo QR
abstract class QrScanningRepository {
  Stream<QrScanResult> watchQrScans();
  MobileScannerController getCameraController();
  void handleBarcodeCapture(BarcodeCapture capture);
  Future<void> startScanner();
  Future<void> stopScanner();
  Future<void> toggleFlash();
  Future<void> switchCamera();
  void dispose();
}

/// Implementación concreta del repositorio
class QrScanningRepositoryImpl implements QrScanningRepository {
  final QrScanningService _service;

  QrScanningRepositoryImpl(this._service);

  @override
  Stream<QrScanResult> watchQrScans() {
    // Aquí aplicamos reglas de negocio, como ignorar lecturas vacías
    return _service.onQrScanned.where((qr) => qr.rawValue.trim().isNotEmpty);
  }

  @override
  MobileScannerController getCameraController() => _service.controller;

  @override
  void handleBarcodeCapture(BarcodeCapture capture) => _service.onDetect(capture);

  @override
  Future<void> startScanner() => _service.start();

  @override
  Future<void> stopScanner() => _service.stop();

  @override
  Future<void> toggleFlash() => _service.toggleTorch();

  @override
  Future<void> switchCamera() => _service.switchCamera();

  @override
  void dispose() => _service.dispose();
}