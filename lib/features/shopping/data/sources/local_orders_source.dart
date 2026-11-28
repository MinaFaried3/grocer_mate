import 'package:grocer_mate/core/storage/json_fields.dart';
import 'package:grocer_mate/core/storage/market_store.dart';

import '../models/order_response.dart';

class const LocalOrdersSource(final MarketStore _store) {
  Future<({List<OrderResponse> orders, bool hasMore})> readPage({
    required int offset,
    required int limit,
  }) async {
    final stored = await _readOrders();
    // Checkout appends orders to the map in placement order.
    final page = stored.values.toList().reversed.skip(offset).take(limit);
    return (
      orders: page.cast<Json>().map(OrderResponse.fromJson).toList(),
      hasMore: offset + limit < stored.length,
    );
  }

  Future<OrderResponse?> readOrder(String id) async {
    final json = (await _readOrders())[id.toLowerCase()] as Json?;
    return json == null ? null : OrderResponse.fromJson(json);
  }

  Future<Json> _readOrders() async =>
      (await _store.read())['orders'] as Json? ?? const {};
}
