import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:grocer_mate/core/helpers/money.dart';
import 'package:grocer_mate/core/theme/theme_context.dart';
import 'package:grocer_mate/core/widgets/market_panel.dart';
import 'package:grocer_mate/core/widgets/status_panel.dart';

import '../../controllers/order_detail_controller.dart';
import '../../../data/models/order_response.dart';
import '../widgets/order_amount_row.dart';

class const OrderDetailScreen({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<OrderDetailController, OrderDetailState>(
        builder: (context, state) => Scaffold(
          //------------ App Bar ---------------

          appBar: AppBar(title: const Text('Order details')),

          //------------ Order Details ---------------
          body: switch (state) {
            OrderDetailLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            OrderDetailFailed() => StatusPanel(
              icon: Icons.error_outline,
              title: 'Couldn’t open order',
              message: 'Try loading the order details again.',
              action: 'Try again',
              onAction: context.read<OrderDetailController>().load,
            ),
            OrderDetailLoaded(order: null) => const StatusPanel(
              icon: Icons.receipt_long_outlined,
              title: 'Order not found',
              message: 'Check the order number and try again.',
            ),
            OrderDetailLoaded(order: final order?) => _OrderDetails(order),
          },
        ),
      );
}

class const _OrderDetails(final OrderResponse order) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final date = order.localDate;
    final status = order.status == 'placed' ? 'Placed' : order.status;
    final localizations = MaterialLocalizations.of(context);
    String amount(num value) => money((value * 100).round());

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: CustomScrollView(
          slivers: [
            //------------ Order Header ---------------

            SliverPadding(
              padding: const .fromLTRB(20, 12, 20, 16),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      'Order ${order.orderId}',
                      style: context.textTheme.headlineSmall,
                    ),
                    Text(
                      date == null
                          ? status
                          : '$status · ${localizations.formatMediumDate(date)}',
                    ),
                    const SizedBox(height: 16),
                    Text('Items', style: context.textTheme.titleLarge),
                  ],
                ),
              ),
            ),

            //------------ Purchased Items ---------------
            SliverPadding(
              padding: const .symmetric(horizontal: 20),
              sliver: SliverList.separated(
                itemCount: order.items.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final item = order.items[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(item.title ?? item.productId),
                    subtitle: Text('${item.qty} × ${amount(item.unitPrice)}'),
                    trailing: Text(amount(item.qty * item.unitPrice)),
                  );
                },
              ),
            ),

            //------------ Order Totals ---------------
            SliverPadding(
              padding: const .fromLTRB(20, 16, 20, 24),
              sliver: SliverToBoxAdapter(
                child: MarketPanel(
                  child: Column(
                    crossAxisAlignment: .stretch,
                    children: [
                      OrderAmountRow('Subtotal', amount(order.subtotal)),
                      OrderAmountRow('Tax', amount(order.tax)),
                      OrderAmountRow('Delivery', amount(order.deliveryFee)),
                      const Divider(),
                      DefaultTextStyle.merge(
                        style: const TextStyle(fontWeight: .w800),
                        child: OrderAmountRow('Total', amount(order.total)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
