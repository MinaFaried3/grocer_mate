import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:grocer_mate/features/app/presentation/controllers/app_connection_cubit.dart';
import 'package:grocer_mate/core/theme/theme_context.dart';
import 'package:grocer_mate/core/widgets/market_panel.dart';

import '../../../data/models/pending_purchase.dart';
import '../../controllers/shopping_bloc.dart';
import '../../controllers/shopping_event.dart';
import '../../controllers/shopping_state.dart';
import 'checkout_sheet.dart';

class const PendingPurchasePanel(
  final PendingPurchase pending,
  final ShopState state, {
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final online = context.select(
      (AppConnectionCubit connection) => connection.online,
    );
    final bloc = context.read<ShoppingBloc>();
    final review = state.review;
    final title = switch ((state.busy, review != null, online)) {
      (true, _, _) => 'Checking your order',
      (_, true, _) => 'Order needs your review',
      (_, _, true) => 'Purchase pending',
      _ => 'Purchase queued',
    };
    return MarketPanel(
      child: Column(
        crossAxisAlignment: .start,
        children: [
          //------------ Status Header ---------------
          Row(
            children: [
              Icon(
                review != null
                    ? Icons.info_outline
                    : Icons.cloud_upload_outlined,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 9),
              Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
            ],
          ),
          const SizedBox(height: 6),

          //------------ Pending Items Summary ---------------
          Text(
            pending.lines
                .map((line) => '${line.quantity} × ${line.product.title}')
                .join(' · '),
          ),

          //------------ Progress or Actions ---------------
          if (state.busy) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(),
          ] else
            Wrap(
              spacing: 7,
              children: [
                if (review != null)
                  FilledButton.tonal(
                    onPressed: () =>
                        showCheckoutReview(context, pending.lines, review),
                    child: const Text('Review changes'),
                  )
                else if (online)
                  FilledButton.tonal(
                    onPressed: () => bloc.add(const PendingRetried()),
                    child: const Text('Retry purchase'),
                  )
                else
                  const Padding(
                    padding: .only(top: 11),
                    child: Text(
                      'We’ll check prices and stock when you reconnect.',
                    ),
                  ),
                if (!pending.attempted || review != null)
                  TextButton(
                    onPressed: () => bloc.add(const PendingCanceled()),
                    child: const Text('Return to cart'),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
