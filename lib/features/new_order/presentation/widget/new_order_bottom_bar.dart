import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';

/// الشريط السفلي: تلميح الحالة + زر الإرسال.
class NewOrderBottomBar extends StatelessWidget {
  final bool hasContent;
  final bool needsPharmacy; // اختار "صيدلية بعينها" ولسه مااختارش
  final bool loading;
  final bool canSubmit;
  final VoidCallback onSubmit;

  const NewOrderBottomBar({
    super.key,
    required this.hasContent,
    required this.needsPharmacy,
    required this.loading,
    required this.canSubmit,
    required this.onSubmit,
  });

  String? get _hint {
    if (!hasContent) {
      return 'اكتب اسم الدواء أو ارفع صورة الروشتة عشان تبعت الطلب';
    }
    if (needsPharmacy) return 'اختار الصيدلية اللي هتبعتلها الطلب';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final hint = _hint;

    return BottomActionBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hint != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                hint,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 12.5, color: AppColors.textSecondary),
              ),
            ),
          SizedBox(
            width: double.infinity,
            child: AppButton(
              label: 'إرسال الطلب',
              icon: Icons.send_rounded,
              loading: loading,
              onPressed: canSubmit ? onSubmit : null,
            ),
          ),
        ],
      ),
    );
  }
}
