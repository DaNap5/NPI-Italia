import '../models/comedor_cart_item.dart';

class KioskQrServerPlatform {
  bool get isRunning => false;
  int get port => 0;

  Future<void> start() async {}

  Uri buildCartOrderUri({
    required String orderCode,
    required List<ComedorCartItem> items,
    required bool isTakeaway,
  }) {
    final totalAmount = items.fold<double>(
      0,
      (sum, item) => sum + item.subtotal,
    );
    final totalCount = items.fold<int>(
      0,
      (sum, item) => sum + item.quantity,
    );
    final encodedItems = items
        .map(
          (item) =>
              '${item.quantity}x ${item.product.name} (${item.subtotal.toStringAsFixed(2)})',
        )
        .join('|');
    final allergenSet = <String>{};
    for (final item in items) {
      allergenSet.addAll(item.product.allergens);
    }

    final query = <String, String>{
      'code': orderCode,
      'mode': isTakeaway ? 'Para llevar' : 'Para tomar aquí',
      'count': totalCount.toString(),
      'items': encodedItems,
      'total': totalAmount.toStringAsFixed(2),
      'allergens': allergenSet.isEmpty ? 'Ninguno' : allergenSet.join(', '),
    };

    final base = Uri.base;
    if ((base.scheme == 'http' || base.scheme == 'https') &&
        base.host.isNotEmpty) {
      return base.resolve('pedido/index.html').replace(queryParameters: query);
    }

    return Uri(
      scheme: 'https',
      host: 'comedores.ugr.es',
      path: '/pedido-rapido',
      queryParameters: query,
    );
  }

  Future<void> dispose() async {}
}
