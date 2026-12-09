import 'package:flutter/material.dart';

import '../../../../core/helpers/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/orders_palette.dart';
import '../../data/modal/order_history_customer.dart';
import 'order_eta_strip.dart';
import 'order_info_row.dart';
import 'order_status_chip.dart';
import 'order_timeline.dart';

/// كارت طلب العميل.
/// - الضغط على الكارت أو "التفاصيل" بيفتح المراحل (Timeline) في مكانه.
/// - [onConfirmArrival] و [onReorder] لو null الأزرار دي مش بتظهر
///   (عشان منعرضش زرار مش شغال).
class OrderCard extends StatefulWidget {
  final OrderHistoryModel order;
  final VoidCallback? onConfirmArrival;
  final VoidCallback? onReorder;

  const OrderCard({
    super.key,
    required this.order,
    this.onConfirmArrival,
    this.onReorder,
  });

  @override
  State<OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<OrderCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final radius = BorderRadius.circular(AppSpacing.radiusCard);
    final showEta =
        order.status == OrderStatus.onTheWay &&
        order.estimatedDeliveryMinutes != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: radius,
        border: Border.all(
          color: order.status == OrderStatus.searching ||
                  order.status == OrderStatus.onTheWay
              ? AppColors.primary.withOpacity(0.45)
              : AppColors.border,
        ),
      ),
      child: Column(
        children: [
          if (showEta) OrderEtaStrip(minutes: order.estimatedDeliveryMinutes!),
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: showEta
                ? const BorderRadius.vertical(bottom: Radius.circular(15))
                : radius,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      OrderStatusChip(status: order.status),
                      const Spacer(),
                      Text(
                        Fmt.orderNo(order.orderNumber),
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    order.details.isEmpty ? 'طلب بصورة روشتة' : order.details,
                    maxLines: _expanded ? null : 2,
                    overflow: _expanded ? null : TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.5,
                      fontWeight: FontWeight.w700,
                      color: OrdersPalette.textDark,
                    ),
                  ),
                  if (order.hasPrescriptionImage) ...[
                    const SizedBox(height: 6),
                    const Row(
                      children: [
                        Icon(
                          Icons.image_outlined,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'مرفق صورة روشتة',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (order.status == OrderStatus.searching) ...[
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: const LinearProgressIndicator(
                        minHeight: 4,
                        backgroundColor: OrdersPalette.searchingBg,
                        color: OrdersPalette.searching,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  OrderInfoRow(
                    pharmacyName: order.pharmacy?.nameAr ?? '',
                    createdAt: order.createdAt,
                    price: order.price,
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    alignment: Alignment.topCenter,
                    child: _expanded
                        ? Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: OrderTimeline(order: order),
                            ),
                          )
                        : const SizedBox(width: double.infinity),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      TextButton.icon(
                        onPressed: () => setState(() => _expanded = !_expanded),
                        icon: Icon(
                          _expanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          size: 20,
                        ),
                        label: Text(
                          _expanded ? 'إخفاء المراحل' : 'مراحل الطلب',
                        ),
                      ),
                      const Spacer(),
                      if (order.status == OrderStatus.onTheWay &&
                          widget.onConfirmArrival != null)
                        ElevatedButton(
                          onPressed: widget.onConfirmArrival,
                          child: const Text('تأكيد الوصول'),
                        ),
                      if (order.status == OrderStatus.delivered &&
                          widget.onReorder != null)
                        OutlinedButton.icon(
                          onPressed: widget.onReorder,
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const Text('اطلب تاني'),
                        ),
                    ],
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
