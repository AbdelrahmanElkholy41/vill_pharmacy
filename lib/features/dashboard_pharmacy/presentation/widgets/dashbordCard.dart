
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/helpers/extensions.dart';
import '../../../../core/routing/routes.dart';
import '../../../new_order/data/models/order_modal.dart';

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

  String _relativeTime(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime.toLocal());

    if (difference.isNegative || difference.inMinutes < 1) {
      return 'الآن';
    }

    if (difference.inMinutes < 60) {
      return 'من ${difference.inMinutes} دقيقة';
    }

    if (difference.inHours < 24) {
      return 'من ${difference.inHours} ساعة';
    }

    if (difference.inDays == 1) {
      return 'أمس';
    }

    return 'من ${difference.inDays} يوم';
  }

  @override
  Widget build(BuildContext context) {
    final customerName = order.customer?.fullName.trim();
    final address = order.customer?.address.trim();

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          context.pushNamed(
            Routes.orderDetailsScreen,
            arguments: order,
          );
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9F7F4),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      order.isTargeted ? 'طلب موجّه' : 'طلب جديد',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _relativeTime(order.createdAt),
                    style: const TextStyle(
                      color: Color(0xFF52616B),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 5),
                  const Icon(
                    Icons.access_time_rounded,
                    size: 15,
                    color: Color(0xFF52616B),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(
                    radius: 19,
                    backgroundColor: Color(0xFFF0F4F5),
                    child: Icon(
                      Icons.person_outline_rounded,
                      color: Color(0xFF52616B),
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customerName?.isNotEmpty == true
                              ? customerName!
                              : 'عميل',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            const Text(
                              'طلب رقم',
                              style: TextStyle(
                                color: Color(0xFF52616B),
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                order.orderNumber,
                                style: const TextStyle(
                                  color: Color(0xFF52616B),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Text(
                order.details.trim().isEmpty
                    ? 'لم يضف العميل تفاصيل للطلب'
                    : order.details,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  height: 1.5,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: Color(0xFF52616B),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      address?.isNotEmpty == true
                          ? address!
                          : 'العنوان سيظهر بعد قبول الطلب',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF52616B),
                        fontSize: 12,
                      ),
                    ),
                  ),
                  if (order.hasPrescriptionImage) ...[
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.image_outlined,
                      color: AppColors.primary,
                      size: 16,
                    ),
                    const SizedBox(width: 3),
                    const Text(
                      'روشتة',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    flex: order.isTargeted ? 3 : 1,
                    child: SizedBox(
                      height: 44,
                      child: ElevatedButton.icon(
                        onPressed: onAccept,
                        icon: const Icon(
                          Icons.check_rounded,
                          size: 18,
                        ),
                        label: const Text(
                          'قبول',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                      ),
                    ),
                  ),

                  if (order.isTargeted) ...[
                    const SizedBox(width: 9),
                    Expanded(
                      flex: 2,
                      child: SizedBox(
                        height: 44,
                        child: OutlinedButton.icon(
                          onPressed: onReject,
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 17,
                          ),
                          label: const Text(
                            'مش متوفر',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFB42318),
                            side: const BorderSide(
                              color: Color(0xFFE7B7B3),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
