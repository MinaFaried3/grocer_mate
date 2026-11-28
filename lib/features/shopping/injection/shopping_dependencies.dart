import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import 'package:grocer_mate/core/injection/dependencies.dart';
import 'package:grocer_mate/core/injection/injector.dart';
import 'package:grocer_mate/features/app/injection/app_dependencies.dart';
import 'package:grocer_mate/features/catalog/injection/catalog_dependencies.dart';

import '../data/repositories/checkout_repository_impl.dart';
import '../data/repositories/shopping_repository_impl.dart';
import '../data/sources/local_orders_source.dart';
import '../data/sources/mock_checkout_remote_ds.dart';
import '../domain/entities/checkout_settings.dart';
import '../domain/repositories/checkout_repository.dart';
import '../domain/repositories/shopping_repository.dart';
import '../presentation/controllers/order_detail_controller.dart';
import '../presentation/controllers/orders_cubit.dart';
import '../presentation/controllers/shopping_bloc.dart';

extension ShoppingDependencies on Injector {
  CheckoutSettings getCheckoutSettings() =>
      singleton(() => _checkoutSource.settings);

  MockCheckoutRemoteDS get _checkoutSource => singleton(
    () => MockCheckoutRemoteDS(
      rootBundle.loadString,
      marketStore,
      mockCatalogRemoteDS,
      settings: CheckoutSettings(),
    ),
  );

  ShoppingBloc createShoppingBloc() => factory(
    () => ShoppingBloc(
      _shoppingRepository,
      _checkoutRepository,
      isOnline,
      connectionChanges: appConnection.changes,
      createPurchaseId: const Uuid().v4,
    ),
  );

  OrdersCubit createOrdersCubit() => factory(() => OrdersCubit(_localOrders));

  OrderDetailController createOrderDetailController(String id) =>
      factoryWithParameter<OrderDetailController, String>(
        (id) => OrderDetailController(_localOrders, id),
        id,
      );

  LocalOrdersSource get _localOrders =>
      singleton(() => LocalOrdersSource(marketStore));

  ShoppingRepository get _shoppingRepository =>
      singleton(() => ShoppingRepositoryImpl(localStorage));

  CheckoutRepository get _checkoutRepository => singleton<CheckoutRepository>(
    () => CheckoutRepositoryImpl(_checkoutSource, isOnline),
  );
}
