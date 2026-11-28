import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:grocer_mate/core/network/connectivity/offline_exception.dart';

import '../../data/models/pending_purchase.dart';
import '../../data/models/shopping_data.dart';
import '../../domain/cart_operations.dart';
import '../../domain/entities/purchase_result.dart';
import '../../domain/repositories/checkout_repository.dart';
import '../../domain/repositories/shopping_repository.dart';
import 'shopping_event.dart';
import 'shopping_state.dart';

class ShoppingBloc(
  final ShoppingRepository _repository,
  final CheckoutRepository _checkout,
  final bool Function() _isOnline, {
  required Stream<bool> connectionChanges,
  required final String Function() createPurchaseId,
}) extends Bloc<ShopEvent, ShopState> {
  this : super(const ShopState()) {
    // Let each action finish saving before the next one reads state.
    on<ShopEvent>(_handle, transformer: (events, mapper) => events.asyncExpand(mapper));
    _subscription = connectionChanges.listen((online) {
      if (online) add(const PendingRetried());
    });
  }

  late final StreamSubscription<bool> _subscription;

  Future<void> _handle(ShopEvent event, Emitter<ShopState> emit) async {
    try {
      switch ((event, state.data)) {
        //------------ Load Saved Shopping Data ---------------

        case (ShopStarted(), null):
          emit(const ShopState());
          final data = await _repository.read();
          emit(ShopState(data: data));
          await _submit(data, emit);
        case (ShopStarted(), _) || (_, null):
          return;

        //------------ Edit Cart and Saved Items ---------------

        case (ItemAdded(:final product), final data?):
          final updated = addProduct(data, product);
          if (updated == null) {
            emit(ShopState(
              data: data,
              review: state.review,
              notice: 'You’ve reached the available quantity.',
            ));
            return;
          }
          await _save(updated, emit, notice: 'Added to cart.');
        case (QuantityAdjusted(:final id, :final delta), final data?):
          await _save(adjustQuantity(data, id, delta), emit);
        case (ItemsMoved(:final ids, :final fromSaved), final data?):
          final moved = moveItems(data, ids, fromSaved: fromSaved);
          final notice = moved.limited
              ? 'Unavailable quantities are still saved.'
              : fromSaved
              ? 'Moved to cart.'
              : 'Saved for later.';
          await _save(moved.data, emit, notice: notice);
        case (ItemsRemoved(:final ids, :final fromSaved), final data?):
          await _save(removeItems(data, ids, fromSaved: fromSaved), emit);

        //------------ Queue, Retry, or Review a Purchase ---------------

        case (CheckoutRequested(), final data?):
          if (data.pending != null || data.cart.isEmpty) return;
          final updated = ShoppingData(
            saved: data.saved,
            pending: PendingPurchase(createPurchaseId(), data.cart),
            lastOrder: data.lastOrder,
          );
          await _save(updated, emit, notice: _isOnline() ? null : _queuedNotice);
          await _submit(updated, emit);
        case (PendingRetried(), final data?):
          if (state.review == null) await _submit(data, emit);
        case (PendingCanceled(), final data?):
          await _cancel(data, emit);
        case (CheckoutAccepted(:final quantities), final data?):
          await _accept(data, quantities, emit);
      }
    } catch (_) {
      final data = state.data;
      emit(data == null
          ? const ShopState(loadError: true)
          : ShopState(
              data: data,
              review: state.review,
              notice: 'We couldn’t save that change. Please try again.',
            ));
    }
  }

  //------------ Cancel or Accept Checkout Changes ---------------

  Future<void> _cancel(ShoppingData data, Emitter<ShopState> emit) async {
    final pending = data.pending;
    if (pending == null) return;
    if (pending.attempted && state.review == null) return;

    final updated = ShoppingData(
      cart: mergeCartLines(data.cart, pending.lines),
      saved: data.saved,
      lastOrder: data.lastOrder,
    );
    await _save(updated, emit, notice: 'Purchase returned to your cart.');
  }

  Future<void> _accept(
    ShoppingData data,
    Map<String, int> quantities,
    Emitter<ShopState> emit,
  ) async {
    final pending = data.pending;
    final review = state.review;
    if (pending == null || review == null) return;

    final lines = review.applyTo(pending.lines, quantities);
    final updated = ShoppingData(
      cart: data.cart,
      saved: data.saved,
      lastOrder: data.lastOrder,
      pending: lines.isEmpty ? null : PendingPurchase(createPurchaseId(), lines),
    );
    await _repository.write(updated);
    emit(ShopState(
      data: updated,
      notice: lines.isEmpty
          ? 'The purchase was canceled because no items remain.'
          : null,
    ));
    await _submit(updated, emit);
  }

  //------------ Submit and Persist the Checkout Result ---------------

  static const _queuedNotice = 'Purchase queued for when you’re online.';

  Future<void> _submit(ShoppingData data, Emitter<ShopState> emit) async {
    var pending = data.pending;
    if (pending == null || !_isOnline()) return;

    var persisted = data;
    emit(ShopState(data: data, busy: true));
    try {
      // Persist the attempt before sending so a retry can reuse its ID.
      if (!pending.attempted) {
        pending = PendingPurchase(pending.id, pending.lines, attempted: true);
        final updated = ShoppingData(
          cart: data.cart,
          saved: data.saved,
          pending: pending,
          lastOrder: data.lastOrder,
        );
        await _repository.write(updated);
        persisted = updated;
      }

      switch (await _checkout.purchase(pending)) {
        case final PurchaseReview review:
          emit(ShopState(data: persisted, review: review));
        case PurchaseCompleted(:final receipt, :final remaining, :final note):
          final completed = ShoppingData(
            cart: remaining.isEmpty ? data.cart : mergeCartLines(data.cart, remaining),
            saved: data.saved,
            lastOrder: receipt ?? data.lastOrder,
          );
          await _save(completed, emit, notice: note);
      }
    } on OfflineException {
      emit(ShopState(data: persisted, notice: _queuedNotice));
    } catch (_) {
      emit(ShopState(
        data: persisted,
        notice: 'Checkout couldn’t finish. Your purchase is saved for retry.',
      ));
    }
  }

  Future<void> _save(
    ShoppingData data,
    Emitter<ShopState> emit, {
    String? notice,
  }) async {
    await _repository.write(data);
    emit(ShopState(
      data: data,
      review: data.pending == null ? null : state.review,
      notice: notice,
    ));
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    await super.close();
  }
}
