import 'package:flutter/material.dart';

import '../../data/modal/all_order_modal.dart';
import 'delivery_list.dart';

/// محتوى التابين: قايمة "في الطريق" وقايمة "تم التوصيل".
class DeliveryTabsView extends StatelessWidget {
  final List<AllOrderModal> onTheWay;
  final List<AllOrderModal> delivered;

  const DeliveryTabsView({
    super.key,
    required this.onTheWay,
    required this.delivered,
  });

  @override
  Widget build(BuildContext context) {
    return TabBarView(
      children: [
        DeliveryList(
          items: onTheWay,
          emptyMessage: 'مفيش طلبات في الطريق دلوقتي',
          emptyIcon: Icons.delivery_dining_outlined,
        ),
        DeliveryList(
          items: delivered,
          emptyMessage: 'مفيش طلبات اتسلمت لسه',
          emptyIcon: Icons.check_circle_outline_rounded,
        ),
      ],
    );
  }
}
