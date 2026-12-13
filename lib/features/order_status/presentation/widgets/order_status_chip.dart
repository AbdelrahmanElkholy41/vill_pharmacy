import 'package:flutter/material.dart';

import '../../../../core/widget/app_widgets.dart';
import '../../data/modal/order_history_customer.dart';
import '../../../../core/theme/orders_palette.dart';

class OrderStatusChip extends StatelessWidget {
  final OrderStatus status;

  const OrderStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, fg, bg, icon) = switch (status) {
      OrderStatus.searching => (
        'بندوّر على صيدلية',
        OrdersPalette.searching,
        OrdersPalette.searchingBg,
        Icons.search_rounded,
      ),
     
      OrderStatus.onTheWay => (
        'في الطريق',
        OrdersPalette.onTheWay,
        OrdersPalette.onTheWayBg,
        Icons.delivery_dining_rounded,
      ),
      OrderStatus.delivered => (
        'تم التوصيل',
        OrdersPalette.delivered,
        OrdersPalette.deliveredBg,
        Icons.check_circle_rounded,
      ),
      OrderStatus.rejected => (
        'اترفض',
        OrdersPalette.rejected,
        OrdersPalette.rejectedBg,
        Icons.cancel_rounded,
      ),
    };

    return StatusPill(label: label, color: fg, background: bg, icon: icon);
  }
}
