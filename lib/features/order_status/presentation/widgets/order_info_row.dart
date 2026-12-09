import 'package:flutter/material.dart';

import '../../../../core/helpers/formatters.dart';
import '../../../../core/widget/app_widgets.dart';

/// سطر الميتا: الصيدلية · الوقت · السعر
class OrderInfoRow extends StatelessWidget {
  final String pharmacyName;
  final DateTime createdAt;
  final double? price;

  const OrderInfoRow({
    super.key,
    required this.pharmacyName,
    required this.createdAt,
    this.price,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: [
        InfoLine(
          icon: Icons.storefront_outlined,
          text: pharmacyName.isEmpty ? 'لسه ما حدش قبل الطلب' : pharmacyName,
        ),
        InfoLine(icon: Icons.schedule_rounded, text: Fmt.relative(createdAt)),
        if (price != null)
          InfoLine(
            icon: Icons.payments_outlined,
            text: Fmt.price(price),
            bold: true,
          ),
      ],
    );
  }
}
