import 'dart:math' as math;

import 'cart_line.dart';

class const CheckoutChange({
  required final int currentPrice,
  required final int available,
}) {
  bool priceChanged(CartLine line) => line.product.price != currentPrice;
  bool stockChanged(CartLine line) => available < line.quantity;

  int quantityFor(CartLine line, [int? requested]) {
    final maxQuantity = math.min(line.quantity, available);
    return (requested ?? maxQuantity).clamp(0, maxQuantity);
  }
}
