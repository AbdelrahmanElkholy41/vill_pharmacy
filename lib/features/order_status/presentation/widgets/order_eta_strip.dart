import 'package:flutter/material.dart';

import '../../../../core/helpers/formatters.dart';
import '../../../../core/theme/orders_palette.dart';

/// شريط أعلى الكارت بيقول الصيدلية بتعمل إيه + الوقت المتوقع.
/// الافتراضي: "طلبك في الطريق إليك".
class OrderEtaStrip extends StatelessWidget {
  final int minutes;
  final String title;
  final IconData icon;
  final Color color;
  final Color background;

  const OrderEtaStrip({
    super.key,
    required this.minutes,
    this.title = 'طلبك في الطريق إليك',
    this.icon = Icons.local_shipping_outlined,
    this.color = OrdersPalette.onTheWay,
    this.background = OrdersPalette.onTheWayBg,
  });

  /// "الصيدلية بتجهز طلبك" بألوان حالة التجهيز.
  const OrderEtaStrip.preparing({super.key, required this.minutes})
      : title = 'الصيدلية بتجهز طلبك',
        icon = Icons.inventory_2_outlined,
        color = OrdersPalette.preparing,
        background = OrdersPalette.preparingBg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            'خلال ${Fmt.minutes(minutes)}',
            style: TextStyle(
              color: color,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
