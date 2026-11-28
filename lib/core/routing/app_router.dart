import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:grocer_mate/core/injection/dependencies.dart';
import 'package:grocer_mate/features/app/presentation/ui/widgets/settings_sheet.dart';
import 'package:grocer_mate/features/catalog/injection/catalog_dependencies.dart';
import 'package:grocer_mate/features/catalog/presentation/controllers/catalog_bloc.dart';
import 'package:grocer_mate/features/catalog/presentation/controllers/catalog_event.dart';
import 'package:grocer_mate/features/catalog/presentation/controllers/product_detail_controller.dart';
import 'package:grocer_mate/features/catalog/presentation/ui/screens/catalog_screen.dart';
import 'package:grocer_mate/features/catalog/presentation/ui/screens/product_screen.dart';
import 'package:grocer_mate/features/shopping/injection/shopping_dependencies.dart';
import 'package:grocer_mate/features/shopping/presentation/controllers/order_detail_controller.dart';
import 'package:grocer_mate/features/shopping/presentation/controllers/orders_cubit.dart';
import 'package:grocer_mate/features/shopping/presentation/controllers/shopping_bloc.dart';
import 'package:grocer_mate/features/shopping/presentation/controllers/shopping_event.dart';
import 'package:grocer_mate/features/shopping/presentation/ui/screens/cart_screen.dart';
import 'package:grocer_mate/features/shopping/presentation/ui/screens/order_detail_screen.dart';
import 'package:grocer_mate/features/shopping/presentation/ui/screens/orders_screen.dart';
import 'package:grocer_mate/features/shopping/presentation/ui/screens/saved_screen.dart';

import 'market_home.dart';
import 'routes_constants.dart';

GoRouter createAppRouter() {
  void showSettings(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => SettingsSheet(settings: injector.getCheckoutSettings()),
    );
  }

  return .new(
    navigatorKey: RoutesConstants.rootNavigatorKey,
    routes: [
      //------------ Navigation Bar Shell Route ---------------
      ShellRoute(
        navigatorKey: RoutesConstants.shellNavigatorKey,
        builder: (context, state, child) => MultiBlocProvider(
          providers: [
            //------------ Shopping Bloc Provider ---------------
            BlocProvider<ShoppingBloc>(
              create: (_) =>
                  injector.createShoppingBloc()..add(const ShopStarted()),
            ),

            //------------ Catalog Bloc Provider ---------------
            BlocProvider<CatalogBloc>(
              lazy: true,
              create: (_) =>
                  injector.createCatalogBloc()..add(const CatalogRefreshed()),
            ),
          ],
          child: MarketHome(location: state.uri.path, child: child),
        ),
        routes: [
          //------------ Home Route ---------------
          GoRoute(
            path: RoutesConstants.home,
            pageBuilder: (context, state) => NoTransitionPage<void>(
              key: state.pageKey,
              child: CatalogScreen(
                onSettings: () => showSettings(context),
                onProductSelected: (id) => context.goNamed(
                  RoutesConstants.productName,
                  pathParameters: {'id': id},
                  extra: context.read<ShoppingBloc>(),
                ),
              ),
            ),
            routes: [
              //------------ Product Route ---------------
              GoRoute(
                path: RoutesConstants.product,
                name: RoutesConstants.productName,
                parentNavigatorKey: RoutesConstants.rootNavigatorKey,
                builder: (context, state) {
                  final id = state.pathParameters['id']!;
                  final shoppingBloc =
                      state.extra as ShoppingBloc? ??
                      RoutesConstants.shellNavigatorKey.currentContext!
                          .read<ShoppingBloc>();
                  return MultiBlocProvider(
                    key: ValueKey(id),
                    providers: [
                      //------------ Shopping Bloc Value Provider ---------------
                      BlocProvider<ShoppingBloc>.value(value: shoppingBloc),

                      //------------ Product Detail Controller Provider ---------------
                      BlocProvider<ProductDetailController>(
                        create: (_) =>
                            injector.createProductDetailController(id)..load(),
                      ),
                    ],
                    child: const ProductScreen(),
                  );
                },
              ),
            ],
          ),

          //------------ Cart Route ---------------
          GoRoute(
            path: RoutesConstants.cart,
            pageBuilder: (context, state) => NoTransitionPage<void>(
              key: state.pageKey,
              child: CartScreen(
                onBrowse: () => context.go(RoutesConstants.home),
                onSettings: () => showSettings(context),
              ),
            ),
          ),

          //------------ Saved Route ---------------
          GoRoute(
            path: RoutesConstants.saved,
            pageBuilder: (context, state) => NoTransitionPage<void>(
              key: state.pageKey,
              child: SavedScreen(
                onBrowse: () => context.go(RoutesConstants.home),
                onSettings: () => showSettings(context),
              ),
            ),
          ),

          //------------ Orders Route ---------------
          GoRoute(
            path: RoutesConstants.orders,
            pageBuilder: (context, state) => NoTransitionPage<void>(
              key: state.pageKey,
              child: BlocProvider<OrdersCubit>(
                create: (_) => injector.createOrdersCubit()..refresh(),
                child: OrdersScreen(
                  onSettings: () => showSettings(context),
                  onOrderSelected: (id) => context.goNamed(
                    RoutesConstants.orderDetailName,
                    pathParameters: {'id': id},
                  ),
                ),
              ),
            ),
            routes: [
              //------------ Order Details Route ---------------

              GoRoute(
                path: RoutesConstants.orderDetail,
                name: RoutesConstants.orderDetailName,
                parentNavigatorKey: RoutesConstants.rootNavigatorKey,
                builder: (context, state) {
                  final id = state.pathParameters['id']!;
                  return BlocProvider<OrderDetailController>(
                    key: ValueKey(id),
                    create: (_) =>
                        injector.createOrderDetailController(id)..load(),
                    child: const OrderDetailScreen(),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
