import '../../data/models/order_receipt.dart';
import 'cart_line.dart';
import 'checkout_change.dart';

sealed class const PurchaseResult();

class const PurchaseReview(final Map<String, CheckoutChange> changes)
    extends PurchaseResult {
  List<CartLine> applyTo(List<CartLine> lines, Map<String, int> quantities) {
    final adjusted = <CartLine>[];
    for (final line in lines) {
      final id = line.product.id;
      final change = changes[id];
      if (change == null) {
        adjusted.add(line);
        continue;
      }

      final quantity = change.quantityFor(line, quantities[id]);
      if (quantity == 0) continue;
      final product = line.product.withAvailability(
        price: change.currentPrice,
        stock: change.available,
      );
      adjusted.add(CartLine(product, quantity));
    }
    return adjusted;
  }
}

class const PurchaseCompleted({
  required final OrderReceipt? receipt,
  final List<CartLine> remaining = const [],
  final String? note,
}) extends PurchaseResult;
