import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../domain/models/qr_scan_result.dart';
import '../../../data/repositories/qr_scanning_repository.dart';

/// Estados mutuamente excluyentes del escáner
sealed class QrScannerState {
  const QrScannerState();
}

/// Estado inicial mientras arranca el hardware de la cámara
final class QrScannerInitializing extends QrScannerState {
  const QrScannerInitializing();
}

/// Estado activo: la cámara está leyendo y esperando un QR
final class QrScannerScanning extends QrScannerState {
  final bool isFlashOn;
  const QrScannerScanning({this.isFlashOn = false});
}

/// Estado final: QR capturado con éxito, listo para cerrar y devolver el dato
final class QrScannerSuccess extends QrScannerState {
  final QrScanResult result;
  const QrScannerSuccess(this.result);
}

class QrScannerViewModel extends ChangeNotifier {
  final QrScanningRepository _repository;
  StreamSubscription<QrScanResult>? _scanSubscription;
  bool _captureLocked = false;

  QrScannerState _state = const QrScannerInitializing();
  QrScannerState get state => _state;

  MobileScannerController get cameraController =>
      _repository.getCameraController();

  QrScannerViewModel({required QrScanningRepository repository})
    : _repository = repository {
    _init();
  }

  void _init() {
    // Suscribimos el ViewModel al stream del repositorio
    _scanSubscription = _repository.watchQrScans().listen(_onQrScanned);

    // Pasamos a estado de escaneo activo
    _state = const QrScannerScanning();
    notifyListeners();
  }

  void onDetect(BarcodeCapture capture) {
    // Permitimos procesar fotogramas hasta que el servicio valide una lectura real
    if (_state is! QrScannerScanning || _captureLocked) return;
    _repository.handleBarcodeCapture(capture);
  }

  void _onQrScanned(QrScanResult result) {
    // Protección estricta: bloqueamos al primer resultado válido para evitar duplicados
    if (_state is QrScannerSuccess || _captureLocked) return;

    _captureLocked = true;
    _repository.stopScanner();
    _state = QrScannerSuccess(result);
    notifyListeners();
  }

  void toggleFlash() {
    if (_state case QrScannerScanning(isFlashOn: final currentFlash)) {
      _repository.toggleFlash();
      _state = QrScannerScanning(isFlashOn: !currentFlash);
      notifyListeners();
    }
  }

  void switchCamera() {
    if (_state is QrScannerScanning) {
      _repository.switchCamera();
    }
  }

  void handleLifecycleState(AppLifecycleState appState) {
    if (_state is! QrScannerScanning || _captureLocked) return;

    if (appState == AppLifecycleState.paused) {
      _repository.stopScanner();
    } else if (appState == AppLifecycleState.resumed) {
      _repository.startScanner();
    }
  }

  @override
  void dispose() {
    _scanSubscription?.cancel();
    _repository.dispose();
    super.dispose();
  }
}
