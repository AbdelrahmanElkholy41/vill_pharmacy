import 'package:flutter/material.dart';

import '../../../../core/helpers/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/modal/order_history_customer.dart';

/// خط زمني لمراحل الطلب (من التواريخ الموجودة في الموديل).
class OrderTimeline extends StatelessWidget {
  final OrderHistoryModel order;
  const OrderTimeline({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final steps = <_Step>[
      _Step('تم إرسال الطلب', order.createdAt),
      if (order.status == OrderStatus.rejected)
        _Step(
          'الصيدلية رفضت الطلب',
          order.rejectedAt,
          note: order.rejectionReason,
          isError: true,
        )
      else ...[
        _Step('صيدلية قبلت الطلب', order.acceptedAt),
        _Step('بيتجهز', order.preparingAt),
        _Step('تم التوصيل', order.deliveredAt),
      ],
    ];

    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          _TimelineTile(step: steps[i], isLast: i == steps.length - 1),
      ],
    );
  }
}

class _Step {
  final String title;
  final DateTime? at;
  final String? note;
  final bool isError;
  _Step(this.title, this.at, {this.note, this.isError = false});
  bool get done => at != null;
}

class _TimelineTile extends StatelessWidget {
  final _Step step;
  final bool isLast;
  const _TimelineTile({required this.step, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final color = step.isError
        ? AppColors.danger
        : step.done
        ? AppColors.primary
        : AppColors.border;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                const SizedBox(height: 3),
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: step.done || step.isError ? color : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: 2),
                  ),
                ),
                if (!isLast)
                  Expanded(child: Container(width: 2, color: AppColors.border)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: step.done ? FontWeight.w700 : FontWeight.w500,
                      color: step.done || step.isError
                          ? AppColors.textPrimary
                          : AppColors.textMuted,
                    ),
                  ),
                  if (step.at != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        Fmt.dateTime(step.at!),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  if (step.note != null && step.note!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'السبب: ${step.note}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.danger,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
