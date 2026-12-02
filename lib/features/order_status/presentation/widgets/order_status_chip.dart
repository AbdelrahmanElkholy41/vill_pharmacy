import 'package:flutter/material.dart';
import '../../data/modal/order_history_customer.dart';
import '../../../../core/theme/orders_palette.dart';

class OrderStatusChip extends StatelessWidget {
  final OrderStatus status;

  const OrderStatusChip({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final (label, fg, bg) = switch (status) {
      OrderStatus.searching => (
          'جاري البحث',
          OrdersPalette.searching,
          OrdersPalette.searchingBg,
        ),
      OrderStatus.onTheWay => (
          'في الطريق',
          OrdersPalette.onTheWay,
          OrdersPalette.onTheWayBg,
        ),
      OrderStatus.delivered => (
          'تم التوصيل',
          OrdersPalette.delivered,
          OrdersPalette.deliveredBg,
        ),
      OrderStatus.rejected => (
          'تم رفض الطلب',
          OrdersPalette.rejected,
          OrdersPalette.rejectedBg,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: fg.withValues(alpha: 0.5),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
