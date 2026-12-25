import 'package:flutter/material.dart';

import '../../../checkout/data/models/order_model.dart';
import '../../../payments/data/models/payment_model.dart';
import '../../../payments/presentation/screens/payment_status_screen.dart';

class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({
    super.key,
    this.order,
    this.orderId,
    this.initialChannel,
  });

  final OrderModel? order;
  final String? orderId;
  final PaymentChannelGroup? initialChannel;

  @override
  Widget build(BuildContext context) {
    final resolvedOrderId = order?.id ?? orderId ?? '';
    return PaymentStatusScreen(
      orderId: resolvedOrderId,
      initialOrder: order,
      initialChannel: initialChannel,
    );
  }
}
