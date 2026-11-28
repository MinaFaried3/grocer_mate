import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:grocer_mate/core/helpers/money.dart';
import 'package:grocer_mate/core/theme/theme_context.dart';
import 'package:grocer_mate/core/widgets/status_panel.dart';

import '../../controllers/orders_cubit.dart';
import '../../controllers/shopping_bloc.dart';
import '../../controllers/shopping_state.dart';

class const OrdersScreen({
  super.key,
  required final VoidCallback onSettings,
  required final ValueChanged<String> onOrderSelected,
}) extends StatefulWidget {
  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState() extends State<OrdersScreen> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_maybeLoadNext);
  }

  void _maybeLoadNext() {
    if (_scroll.position.extentAfter > 360) return;
    final cubit = context.read<OrdersCubit>();
    if (!cubit.state.failed) cubit.loadMore();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrdersCubit>();
    return BlocListener<ShoppingBloc, ShopState>(
      listenWhen: (before, after) =>
          before.data != null &&
          before.data?.lastOrder?.id != after.data?.lastOrder?.id,
      listener: (_, _) => cubit.refresh(),
      child: RefreshIndicator(
        onRefresh: cubit.refresh,
        child: BlocBuilder<OrdersCubit, OrdersState>(
          builder: (context, state) => CustomScrollView(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              //------------ Orders Header ---------------

              SliverAppBar(
                primary: false,
                automaticallyImplyLeading: false,
                titleSpacing: 20,
                toolbarHeight: 72,
                title: Text('Orders', style: context.textTheme.headlineLarge),
                actionsPadding: const .only(right: 20),
                actions: [
                  IconButton.outlined(
                    tooltip: 'Settings',
                    onPressed: widget.onSettings,
                    icon: const Icon(Icons.tune_rounded, size: 21),
                  ),
                ],
              ),

              //------------ Initial Loading, Error, or Empty State ---------------
              if (state.orders.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: state.loading
                      ? const Center(child: CircularProgressIndicator())
                      : state.failed
                      ? StatusPanel(
                          icon: Icons.error_outline,
                          title: 'Couldn’t load orders',
                          message: 'Try loading your order history again.',
                          action: 'Try again',
                          onAction: cubit.refresh,
                        )
                      : const StatusPanel(
                          icon: Icons.receipt_long_outlined,
                          title: 'No orders yet',
                          message: 'Your completed orders will appear here.',
                        ),
                )
              else ...[
                //------------ Order List ---------------

                SliverPadding(
                  padding: const .symmetric(horizontal: 20),
                  sliver: SliverList.separated(
                    itemCount: state.orders.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final order = state.orders[index];
                      final date = order.localDate;
                      final total = money((order.total * 100).round());
                      final localizations = MaterialLocalizations.of(context);
                      return Card(
                        key: ValueKey(order.orderId),
                        margin: EdgeInsets.zero,
                        clipBehavior: .antiAlias,
                        child: ListTile(
                          leading: const Icon(Icons.receipt_long_outlined),
                          title: Text('Order ${order.orderId}'),
                          subtitle: Text(
                            date == null
                                ? total
                                : '${localizations.formatMediumDate(date)} · $total',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => widget.onOrderSelected(order.orderId),
                        ),
                      );
                    },
                  ),
                ),

                //------------ Pagination Footer ---------------
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const .fromLTRB(20, 14, 20, 24),
                    child: Center(
                      child: state.loading
                          ? const CircularProgressIndicator()
                          : state.failed
                          ? Column(
                              children: [
                                const Text('Couldn’t load more orders.'),
                                OutlinedButton(
                                  onPressed: cubit.loadMore,
                                  child: const Text('Retry page'),
                                ),
                              ],
                            )
                          : state.hasMore
                          ? OutlinedButton(
                              onPressed: cubit.loadMore,
                              child: const Text('Load more'),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
