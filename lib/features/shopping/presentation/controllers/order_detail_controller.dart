import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/order_response.dart';
import '../../data/sources/local_orders_source.dart';

sealed class OrderDetailState {
  const OrderDetailState();
}

class const OrderDetailLoading() extends OrderDetailState;

class const OrderDetailLoaded(final OrderResponse? order)
    extends OrderDetailState;

class const OrderDetailFailed() extends OrderDetailState;

class OrderDetailController(final LocalOrdersSource _source, final String _id)
    extends Cubit<OrderDetailState> {
  this : super(const OrderDetailLoading());

  Future<void> load() async {
    emit(const OrderDetailLoading());
    try {
      final order = await _source.readOrder(_id);
      if (!isClosed) emit(OrderDetailLoaded(order));
    } catch (_) {
      if (!isClosed) emit(const OrderDetailFailed());
    }
  }
}
