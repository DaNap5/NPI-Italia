import '../models/comedor_cart_item.dart';
import 'kiosk_qr_server_stub.dart'
    if (dart.library.io) 'kiosk_qr_server_io.dart' as impl;

class KioskQrServer {
  final impl.KioskQrServerPlatform _delegate = impl.KioskQrServerPlatform();

  bool get isRunning => _delegate.isRunning;
  int get port => _delegate.port;

  Future<void> start() => _delegate.start();

  Uri buildCartOrderUri({
    required String orderCode,
    required List<ComedorCartItem> items,
    required bool isTakeaway,
  }) =>
      _delegate.buildCartOrderUri(
        orderCode: orderCode,
        items: items,
        isTakeaway: isTakeaway,
      );

  Future<void> dispose() => _delegate.dispose();
}
