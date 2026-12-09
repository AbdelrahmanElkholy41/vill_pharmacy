import 'package:flutter/material.dart';

import '../../../../core/helpers/extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';
import '../../../new_order/data/models/order_modal.dart';

/// كارت طلب وارد للصيدلي.
/// - الضغط على الكارت: تفاصيل الطلب.
/// - "قبول" أساسي. "رفض" بيظهر بس للطلبات الموجهة للصيدلية.
class DashboardOrderCard extends StatelessWidget {
  final IncomingOrderModel order;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const DashboardOrderCard({
    super.key,
    required this.order,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final address = order.customer?.address ?? '';

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () =>
          context.pushNamed(Routes.orderDetailsScreen, arguments: order),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // الحالة + الوقت
            Row(
              children: [
                StatusPill(
                  label: order.isTargeted ? 'موجّه لصيدليتك' : 'طلب جديد',
                  color: order.isTargeted ? AppColors.info : AppColors.primary,
                  background: order.isTargeted
                      ? AppColors.infoBg
                      : AppColors.primaryLight,
                  icon: order.isTargeted
                      ? Icons.push_pin_rounded
                      : Icons.fiber_manual_record,
                ),
                const Spacer(),
                Text(
                  Fmt.relative(order.createdAt),
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // الدواء (أهم معلومة)
            Text(
              order.details.isEmpty ? 'طلب بصورة روشتة' : order.details,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 17,
                height: 1.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),

            // ميتا
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                InfoLine(
                  icon: Icons.tag_rounded,
                  text: Fmt.orderNo(order.orderNumber),
                ),
                if (order.hasPrescriptionImage)
                  const InfoLine(
                    icon: Icons.image_outlined,
                    text: 'روشتة مرفقة',
                    color: AppColors.primary,
                    bold: true,
                  ),
                if (address.isNotEmpty)
                  InfoLine(icon: Icons.location_on_outlined, text: address),
              ],
            ),
            const SizedBox(height: 16),

            // الإجراءات
            Row(
              children: [
                if (order.isTargeted) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onReject,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.danger,
                        side: BorderSide(
                          color: AppColors.danger.withOpacity(0.5),
                        ),
                      ),
                      child: const Text('رفض'),
                    ),
                  ),
                  const SizedBox(width: 10),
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
          ],
        ),
      ),
    );
  }
}
