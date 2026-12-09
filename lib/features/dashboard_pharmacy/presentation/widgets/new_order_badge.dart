import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// شريط حالة أعلى تفاصيل الطلب: "بانتظار قرارك".
class NewOrderBadge extends StatelessWidget {
  const NewOrderBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.infoBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
      ),
      child: const Row(
        children: [
          Icon(Icons.hourglass_top_rounded, color: AppColors.info, size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'بانتظار قرارك',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.info,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
