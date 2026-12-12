import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';

/// الشريط السفلي في تسجيل الصيدلية: تلميح الموقع + زر التسجيل.
class RegisterBottomBar extends StatelessWidget {
  final bool locationReady;
  final bool saving;
  final VoidCallback onSubmit;

  const RegisterBottomBar({
    super.key,
    required this.locationReady,
    required this.saving,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return BottomActionBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!locationReady)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                'لازم نحدد موقع الصيدلية قبل التسجيل',
                style: TextStyle(
                    fontSize: 12.5, color: AppColors.textSecondary),
              ),
            ),
          SizedBox(
            width: double.infinity,
            child: AppButton(
              label: 'تسجيل الصيدلية',
              icon: Icons.check_rounded,
              loading: saving,
              onPressed: locationReady ? onSubmit : null,
            ),
          ),
        ],
      ),
    );
  }
}
