# GrocerMate

Flutter app for Android, iOS, and web. Start with [main.dart](lib/main.dart) for startup and the [router](lib/core/routing/app_router.dart) for screen and controller wiring.

## Run locally

Use Flutter 3.50 with Dart 3.14 or a compatible newer SDK.

```sh
flutter pub get
flutter run
flutter analyze
```

For Chrome, run `flutter run -d chrome --no-web-resources-cdn`. The app reads bundled JSON fixtures. The [standalone mock API](tool/mock_api_server.dart) exposes the same mock sources over HTTP for endpoint testing. Start it with `dart run tool/mock_api_server.dart 8080`.

## Architecture

```text
lib/
├── main.dart                 App entry point
├── core/
│   ├── injection/            Shared GetIt-backed injector
│   ├── routing/              GoRouter routes and MarketHome shell
│   ├── network/              Endpoint constants and connectivity adapter
│   ├── storage/              Hive CE adapter and shared mock market state
│   ├── theme/                Light and dark themes
│   ├── helpers/              Shared money formatting
│   └── widgets/              Shared UI
└── features/
    ├── app/                  App root, connectivity banner, and settings
    ├── catalog/              Browse, search, filters, deals, and product detail
    └── shopping/             Cart, saved items, checkout, and order history
assets/mock_api/               Catalog and checkout fixtures
tool/mock_api_server.dart      Standalone HTTP fixture server
```

Inside `catalog` and `shopping`, `presentation/` holds screens and Bloc/Cubit controllers, `domain/` holds entities and repository contracts, and `data/` holds JSON models, repository implementations, and data sources. Each feature keeps its dependency wiring in `injection/`.

## How the components work together

- **App and navigation.** Startup waits for the first state from `AppConnectionCubit`. The cubit combines device connectivity with the Settings offline toggle and drives the offline banner. The `MarketHome` shell provides `CatalogBloc` and `ShoppingBloc` to its four tabs. Product and order details open full-screen with their own controllers. Product detail reuses the shell’s `ShoppingBloc`. [Startup](lib/core/injection/dependencies.dart) · [Routes and providers](lib/core/routing/app_router.dart)
- **Catalog.** `CatalogBloc` handles debounced search, category and brand filters, deals, and pagination. It shares `CatalogRepositoryImpl` with `ProductDetailController`. The repository reads from the bundled mock source and caches products and details in Hive CE for offline browsing. [Catalog repository](lib/features/catalog/data/repositories/catalog_repository_impl.dart)
- **Cart and saved items.** `ShoppingBloc` persists quantity changes, removals, and individual or bulk moves between Cart and Saved in Hive CE. Cart also shows an order estimate. [ShoppingBloc](lib/features/shopping/presentation/controllers/shopping_bloc.dart)
- **Checkout.** `ShoppingBloc` saves one pending purchase before sending it through `CheckoutRepositoryImpl`. It retries on startup or reconnect with the same idempotency key. `MarketHome` opens a review sheet when prices or stock change. Confirming a revised purchase assigns a new key, and partial fulfillment returns unfilled quantities to the cart. [Checkout repository](lib/features/shopping/data/repositories/checkout_repository_impl.dart) · [MarketHome](lib/core/routing/market_home.dart)
- **Orders.** The mock checkout source writes receipts and availability to `MarketStore`. The catalog reads those price and stock updates. `OrdersCubit` and `OrderDetailController` use `LocalOrdersSource` to page through receipts and open one by ID. [Mock checkout source](lib/features/shopping/data/sources/mock_checkout_remote_ds.dart) · [Local orders source](lib/features/shopping/data/sources/local_orders_source.dart)

## Quick review flow

1. On a fresh install with the app online, search for **Milk 2% 1L** and **Sourdough Bread** and add both to Cart. Move one item to Saved and back.
2. In Settings, choose **Price and stock changes** and enable **Offline mode**. Tap **Queue purchase** in Cart.
3. Turn Offline mode off. Accept the new milk price, remove the unavailable bread, and confirm. Open the receipt in Orders.

[Video walkthrough](walkthrough/grocermate_walkthrough.mp4)
