import 'package:flutter/material.dart';

import '../../../../core/helpers/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';
import '../../data/modal/all_order_modal.dart';

/// كارت طلب في مرحلة التوصيل (في الطريق / تم التوصيل).
class StatusCard extends StatelessWidget {
  final AllOrderModal order;

  /// لو متمرر، بيظهر زرار "تأكيد التسليم" على الطلبات اللي لسه في الطريق.
  final VoidCallback? onMarkDelivered;

  const StatusCard({super.key, required this.order, this.onMarkDelivered});

  bool get isDelivering =>
      order.status == 'accepted' || order.status == 'preparing';

  /// الوقت المتوقع للوصول = وقت القبول + الدقائق اللي الصيدلي حددها.
  String? get _eta {
    final accepted = order.acceptedAt;
    final minutes = order.estimatedDeliveryMinutes;
    if (!isDelivering || accepted == null || minutes == null) return null;
    return Fmt.time(accepted.add(Duration(minutes: minutes)));
  }

  @override
  Widget build(BuildContext context) {
    final address = order.customer.address ?? '';
    final eta = _eta;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              StatusPill(
                label: isDelivering ? 'في الطريق' : 'تم التوصيل',
                color: isDelivering ? AppColors.warning : AppColors.success,
                background: isDelivering
                    ? AppColors.warningBg
                    : AppColors.successBg,
                icon: isDelivering
                    ? Icons.delivery_dining_rounded
                    : Icons.check_circle_rounded,
              ),
              const Spacer(),
              Text(
                Fmt.orderNo(order.orderNumber),
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            order.details.isEmpty ? 'طلب بصورة روشتة' : order.details,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              height: 1.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          if (order.hasPrescriptionImage) ...[
            const SizedBox(height: 6),
            const InfoLine(
              icon: Icons.image_outlined,
              text: 'روشتة مرفقة',
              color: AppColors.primary,
            ),
          ],
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              InfoLine(
                icon: Icons.person_outline_rounded,
                text: order.customer.fullName,
              ),
              InfoLine(
                icon: Icons.location_on_outlined,
                text: address.isEmpty ? 'العنوان غير متوفر' : address,
              ),
              InfoLine(
                icon: Icons.payments_outlined,
                text: Fmt.price(order.price),
                color: AppColors.primary,
                bold: true,
              ),
            ],
          ),
          if (eta != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.warningBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.schedule_rounded,
                    size: 18,
                    color: AppColors.warning,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'الوصول المتوقع $eta',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.warning,
                    ),
                  ),
                ],
              ),
            ),
          ] else if (!isDelivering && order.deliveredAt != null) ...[
            const SizedBox(height: 12),
            InfoLine(
              icon: Icons.check_circle_outline_rounded,
              text: 'اتسلم ${Fmt.dateTime(order.deliveredAt!)}',
              color: AppColors.success,
            ),
          ],
          if (isDelivering && onMarkDelivered != null) ...[
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: onMarkDelivered,
              icon: const Icon(Icons.check_circle_outline_rounded, size: 20),
              label: const Text('تأكيد التسليم'),
            ),
          ],
        ],
      ),
    );
  }
}
