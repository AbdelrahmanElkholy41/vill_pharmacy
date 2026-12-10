import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';

/// أهم تحكم للصيدلي: فتح/غلق استقبال الطلبات.
class PharmacyOpenToggleCard extends StatelessWidget {
  final bool isOpen;
  final ValueChanged<bool> onChanged;

  const PharmacyOpenToggleCard({
    super.key,
    required this.isOpen,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: isOpen ? AppColors.successBg : AppColors.surface,
      borderColor: isOpen ? AppColors.success.withOpacity(0.35) : null,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: MergeSemantics(
        child: Row(
          children: [
            Icon(
              isOpen
                  ? Icons.storefront_rounded
                  : Icons.store_mall_directory_outlined,
              color: isOpen ? AppColors.success : AppColors.textMuted,
              size: 28,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isOpen ? 'الصيدلية مفتوحة' : 'الصيدلية مغلقة',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isOpen
                        ? 'بتستقبل طلبات جديدة دلوقتي'
                        : 'العملاء مش هيقدروا يبعتولك طلبات',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Switch(value: isOpen, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}
