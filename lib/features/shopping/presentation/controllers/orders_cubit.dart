import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/order_response.dart';
import '../../data/sources/local_orders_source.dart';

class const OrdersState({
  final List<OrderResponse> orders = const [],
  final bool hasMore = false,
  final bool loading = false,
  final bool failed = false,
});

class OrdersCubit(final LocalOrdersSource _source) extends Cubit<OrdersState> {
  this : super(const OrdersState(loading: true));

  static const _pageSize = 8;
  int _generation = 0;

  Future<void> refresh() => _load(const []);

  Future<void> loadMore() async {
    if (state.loading || !state.hasMore) return;
    await _load(state.orders);
  }

  Future<void> _load(List<OrderResponse> orders) async {
    final generation = ++_generation;
    final hasMore = orders.isNotEmpty;
    emit(OrdersState(orders: orders, hasMore: hasMore, loading: true));
    try {
      final page = await _source.readPage(
        offset: orders.length,
        limit: _pageSize,
      );
      if (isClosed || generation != _generation) return;
      emit(
        OrdersState(orders: [...orders, ...page.orders], hasMore: page.hasMore),
      );
    } catch (_) {
      if (isClosed || generation != _generation) return;
      emit(OrdersState(orders: orders, hasMore: hasMore, failed: true));
    }
  }
}
