import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';

/// بطاقة "الدواء المطلوب" (النص اللي كتبه العميل) — أهم معلومة لقرار الصيدلي.
class OrderNotesCard extends StatelessWidget {
  final String notes;

  const OrderNotesCard({super.key, required this.notes});

  @override
  Widget build(BuildContext context) {
    final empty = notes.trim().isEmpty;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(
                Icons.medication_outlined,
                size: 20,
                color: AppColors.primary,
              ),
              SizedBox(width: 8),
              Text(
                'الدواء المطلوب',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            empty ? 'العميل أرفق صورة روشتة بدون وصف مكتوب.' : notes,
            style: TextStyle(
              fontSize: empty ? 14 : 18,
              height: 1.6,
              fontWeight: empty ? FontWeight.w400 : FontWeight.w700,
              color: empty ? AppColors.textSecondary : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
