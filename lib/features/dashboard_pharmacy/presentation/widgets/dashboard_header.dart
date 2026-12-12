import 'package:flutter/material.dart';

import '../../../../core/helpers/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';

/// عنوان لوحة الوارد + عدّاد الطلبات الجديدة.
class DashboardHeader extends StatelessWidget {
  /// null = لسه بيحمّل / فيه خطأ
  final int? count;
  const DashboardHeader({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'الطلبات الواردة',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          if (count != null && count! > 0)
            StatusPill(
              label: '${Fmt.digits(count!)} جديد',
              color: Colors.white,
              background: AppColors.primary,
            ),
        ],
      ),
    );
  }
}
