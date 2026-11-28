import '../../data/models/pending_purchase.dart';
import '../entities/purchase_result.dart';

abstract interface class CheckoutRepository {
  Future<PurchaseResult> purchase(PendingPurchase purchase);
}
