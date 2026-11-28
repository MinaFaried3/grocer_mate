import 'dart:math' as math;

import 'package:grocer_mate/features/catalog/domain/entities/catalog.dart';

import '../data/models/shopping_data.dart';
import 'entities/cart_line.dart';
import 'entities/cart_product.dart';

ShoppingData? addProduct(ShoppingData data, Product product) {
  final current = data.cart
      .where((line) => line.product.id == product.id)
      .firstOrNull;
  if ((current?.quantity ?? 0) >= product.stock) return null;
  return data.withLists(
    cart: mergeCartLines(data.cart, [CartLine(CartProduct.fromProduct(product), 1)]),
  );
}

ShoppingData adjustQuantity(ShoppingData data, String id, int delta) =>
    data.withLists(
      cart: [
        for (final line in data.cart)
          if (line.product.id == id)
            line.withQuantity(
              (line.quantity + delta).clamp(
                1,
                math.max(line.quantity, line.product.stock),
              ),
            )
          else
            line,
      ],
    );

ShoppingData removeItems(
  ShoppingData data,
  Set<String> ids, {
  required bool fromSaved,
}) {
  final source = fromSaved ? data.saved : data.cart;
  final remaining = source.where((line) => !ids.contains(line.product.id)).toList();
  return fromSaved
      ? data.withLists(saved: remaining)
      : data.withLists(cart: remaining);
}

({ShoppingData data, bool limited}) moveItems(
  ShoppingData data,
  Set<String> ids, {
  required bool fromSaved,
}) {
  final source = fromSaved ? data.saved : data.cart;
  final target = [...(fromSaved ? data.cart : data.saved)];
  final remaining = <CartLine>[];
  var limited = false;

  // Leave any quantity that cannot fit in the cart on the saved list.
  for (final line in source) {
    final id = line.product.id;
    if (!ids.contains(id)) {
      remaining.add(line);
      continue;
    }

    var quantity = line.quantity;
    if (fromSaved) {
      final existing = target.where((other) => other.product.id == id).firstOrNull;
      final stock = existing?.product.stock ?? line.product.stock;
      quantity = math.min(quantity, math.max(stock - (existing?.quantity ?? 0), 0));
    }
    if (quantity > 0) _addLine(target, line.withQuantity(quantity));
    if (quantity < line.quantity) {
      remaining.add(line.withQuantity(line.quantity - quantity));
      limited = true;
    }
  }

  final updated = fromSaved
      ? data.withLists(cart: target, saved: remaining)
      : data.withLists(cart: remaining, saved: target);
  return (data: updated, limited: limited);
}

List<CartLine> mergeCartLines(List<CartLine> cart, List<CartLine> added) {
  final merged = [...cart];
  for (final line in added) {
    _addLine(merged, line);
  }
  return merged;
}

void _addLine(List<CartLine> lines, CartLine added) {
  final index = lines.indexWhere((line) => line.product.id == added.product.id);
  if (index < 0) {
    lines.add(added);
  } else {
    lines[index] = lines[index].withQuantity(lines[index].quantity + added.quantity);
  }
}
