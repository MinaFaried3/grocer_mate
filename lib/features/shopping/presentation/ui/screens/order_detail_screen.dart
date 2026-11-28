import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:grocer_mate/core/widgets/status_panel.dart';

import '../../controllers/order_detail_controller.dart';
import '../widgets/order_details.dart';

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
            OrderDetailLoaded(order: final order?) => OrderDetails(order),
          },
        ),
      );
}
