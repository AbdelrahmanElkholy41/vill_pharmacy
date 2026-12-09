import 'package:flutter/material.dart';

import '../../../../core/helpers/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';
import '../../../order_status/data/modal/order_history_customer.dart';

/// صف طلب سابق في البروفايل.
class OrderTile extends StatelessWidget {
  final OrderHistoryModel order;

  const OrderTile({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.medication_outlined,
            color: AppColors.primary,
            size: 22,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                order.details.isEmpty ? 'طلب بصورة روشتة' : order.details,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${Fmt.orderNo(order.orderNumber)} · ${Fmt.relative(order.createdAt)}',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        if (order.price != null)
          Text(
            Fmt.price(order.price),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          )
        else
          const StatusPill(
            label: 'تم الاستلام',
            color: AppColors.success,
            background: AppColors.successBg,
          ),
      ],
    );
  }
}
