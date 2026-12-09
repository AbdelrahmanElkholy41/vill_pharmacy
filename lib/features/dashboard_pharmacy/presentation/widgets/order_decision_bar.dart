import 'package:flutter/material.dart';

import '../../../../core/widget/app_widgets.dart';
import '../../../../core/theme/app_colors.dart';

/// الشريط السفلي في تفاصيل الطلب: قبول (أساسي) + رفض (لو متاح).
class OrderDecisionBar extends StatelessWidget {
  final VoidCallback onAccept;
  final VoidCallback? onReject; // null = الرفض مش متاح لهذا الطلب

  const OrderDecisionBar({super.key, required this.onAccept, this.onReject});

  @override
  Widget build(BuildContext context) {
    return BottomActionBar(
      child: Row(
        children: [
          if (onReject != null) ...[
            Expanded(
              child: OutlinedButton(
                onPressed: onReject,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  side: BorderSide(color: AppColors.danger.withOpacity(0.5)),
                ),
                child: const Text('رفض'),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            flex: 2,
            child: ElevatedButton.icon(
              onPressed: onAccept,
              icon: const Icon(Icons.check_rounded, size: 20),
              label: const Text('قبول الطلب'),
            ),
          ),
        ],
      ),
    );
  }
}
