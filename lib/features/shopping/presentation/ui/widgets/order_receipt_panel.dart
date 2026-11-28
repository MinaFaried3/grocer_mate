import 'package:material_ui/material_ui.dart';

import 'package:grocer_mate/core/helpers/money.dart';
import 'package:grocer_mate/core/theme/theme_context.dart';
import 'package:grocer_mate/core/widgets/market_panel.dart';

import '../../../data/models/order_receipt.dart';

class const OrderReceiptPanel(final OrderReceipt order, {super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return MarketPanel(
      child: Row(
        children: [
          //------------ Check Avatar ---------------
          CircleAvatar(
            radius: 20,
            backgroundColor: colors.primaryContainer,
            foregroundColor: colors.onPrimaryContainer,
            child: const Icon(Icons.check_rounded),
          ),
          const SizedBox(width: 12),

          //------------ Receipt Details ---------------
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text('Order placed', style: context.textTheme.titleMedium),
                Text('Order ${order.id} · ${money(order.total)}'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
