import 'package:equatable/equatable.dart';

import '../../data/models/shopping_data.dart';
import '../../domain/entities/purchase_result.dart';

class const ShopState({
  final ShoppingData? data,
  final bool busy = false,
  final bool loadError = false,
  final PurchaseReview? review,
  final String? notice,
}) extends Equatable {
  int get cartQty => data?.cartQty ?? 0;

  int get savedQty => data?.savedQty ?? 0;

  @override
  List<Object?> get props => [data, busy, loadError, review, notice];
}
