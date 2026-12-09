import 'package:flutter/material.dart';

import '../../../../core/helpers/formatters.dart';
import '../../../../core/theme/orders_palette.dart';

/// شريط "طلبك في الطريق" أعلى الكارت.
class OrderEtaStrip extends StatelessWidget {
  final int minutes;
  const OrderEtaStrip({super.key, required this.minutes});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: OrdersPalette.onTheWayBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.local_shipping_outlined,
            size: 18,
            color: OrdersPalette.onTheWay,
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'طلبك في الطريق إليك',
              style: TextStyle(
                color: OrdersPalette.onTheWay,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            'خلال ${Fmt.minutes(minutes)}',
            style: const TextStyle(
              color: OrdersPalette.onTheWay,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
