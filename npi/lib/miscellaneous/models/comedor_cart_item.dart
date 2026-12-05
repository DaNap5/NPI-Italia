import 'comedor_menu.dart';

class ComedorCartItem {
  final ComedorProduct product;
  final int quantity;

  const ComedorCartItem({
    required this.product,
    required this.quantity,
  });

  double get subtotal => product.price * quantity;

  String get formattedSubtotal =>
      '${subtotal.toStringAsFixed(2).replaceAll('.', ',')} €';

  ComedorCartItem copyWith({int? quantity}) {
    return ComedorCartItem(
      product: product,
      quantity: quantity ?? this.quantity,
    );
  }
}
