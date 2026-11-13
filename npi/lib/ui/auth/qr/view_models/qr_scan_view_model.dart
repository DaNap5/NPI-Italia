import 'package:flutter/foundation.dart';
import 'package:npi/data/repositories/user/user_repository.dart';
import 'package:npi/domain/models/qr_scan_result.dart';

/// Estados posibles de la pantalla de autenticación por QR
sealed class QrScanState {
  const QrScanState();
}

final class QrScanIdle extends QrScanState {
  const QrScanIdle();
}

final class QrScanLoading extends QrScanState {
  const QrScanLoading();
}

final class QrScanError extends QrScanState {
  final String message;
  const QrScanError(this.message);
}

class QrScanViewModel extends ChangeNotifier {
  final UserRepository _userRepository;

  QrScanViewModel({
    UserRepository? userRepository,
  }) : _userRepository = userRepository ?? UserRepository();

  QrScanState _state = const QrScanIdle();
  QrScanState get state => _state;

  bool get isLoading => _state is QrScanLoading;

  /// Mantiene el nombre exacto requerido, procesando el resultado del escáner
  Future<String> simulateScan(QrScanResult? scanResult) async {
    if (_state is QrScanLoading) {
      throw StateError('Ya hay un escaneo en curso.');
    }

    // Si el usuario volvió atrás sin escanear, restauramos estado y cancelamos sin error visual
    if (scanResult == null || scanResult.rawValue.trim().isEmpty) {
      _state = const QrScanIdle();
      notifyListeners();
      throw StateError('Escaneo cancelado por el usuario.');
    }

    _state = const QrScanLoading();
    notifyListeners();

    try {
      final username = scanResult.rawValue.trim();
      await _userRepository.storeUserSession(username);
      _state = const QrScanIdle();
      return username;
    } catch (e) {
      _state = const QrScanError('No se ha podido completar el escaneo.');
      rethrow;
    } finally {
      notifyListeners();
    }
  }
}