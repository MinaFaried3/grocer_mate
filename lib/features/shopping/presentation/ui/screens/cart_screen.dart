import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:grocer_mate/core/widgets/status_panel.dart';

import '../../controllers/shopping_bloc.dart';
import '../../controllers/shopping_state.dart';
import '../widgets/cart_summary.dart';
import '../widgets/order_receipt_panel.dart';
import '../widgets/pending_purchase_panel.dart';
import '../widgets/shopping_items_list.dart';

class const CartScreen({
  super.key,
  required final VoidCallback onBrowse,
  required final VoidCallback onSettings,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => BlocBuilder<ShoppingBloc, ShopState>(
    builder: (context, state) {
      final data = state.data;
      final pending = data?.pending;
      final receipt = data?.lastOrder;
      return ShoppingItemsList(
        title: 'Your cart',
        saved: false,
        state: state,
        onSettings: onSettings,

        //------------ Checkout Status ---------------
        header: pending != null
            ? PendingPurchasePanel(pending, state)
            : receipt != null
            ? OrderReceiptPanel(receipt)
            : null,

        //------------ Cart Content ---------------
        emptyState: StatusPanel(
          icon: Icons.shopping_bag_outlined,
          title: 'Your cart is empty',
          message: 'Pick a few groceries to get started.',
          action: 'Browse groceries',
          onAction: onBrowse,
        ),
        footer: data == null ? null : CartSummary(data),
      );
    },
  );
}
