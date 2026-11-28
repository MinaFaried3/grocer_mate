import 'dart:math' as math;

import 'cart_line.dart';

class const OrderTotals({
  required final int subtotal,
  required final int discount,
  required final int tax,
  required final int delivery,
}) {
  static const freeDeliveryThreshold = 2500;

  int get total => subtotal - discount + tax + delivery;

  factory forLines(Iterable<CartLine> lines) {
    var subtotal = 0;
    var discount = 0;
    for (final line in lines) {
      final product = line.product;
      final listPrice = math.max(product.originalPrice, product.price);
      subtotal += listPrice * line.quantity;
      discount += (listPrice - product.price) * line.quantity;
    }
    final net = subtotal - discount;
    return OrderTotals(
      subtotal: subtotal,
      discount: discount,
      tax: (net * 5 + 50) ~/ 100,
      delivery: net == 0 || net >= freeDeliveryThreshold ? 0 : 100,
    );
  }
}
