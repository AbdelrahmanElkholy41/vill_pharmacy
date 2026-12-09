import 'package:flutter/material.dart';

import '../../../../core/helpers/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';
import '../../data/models/pharmacy_modal.dart';

/// رأس بروفايل الصيدلية: الاسم + الحالة + إحصائيات.
class PharmacyHeader extends StatelessWidget {
  final PharmacyModel pharmacy;
  const PharmacyHeader({super.key, required this.pharmacy});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.local_pharmacy_rounded,
                  color: Colors.white,
                  size: 32,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pharmacy.name.ar,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    StatusPill(
                      label: pharmacy.isOpen ? 'مفتوحة' : 'مغلقة',
                      color: pharmacy.isOpen
                          ? AppColors.success
                          : AppColors.danger,
                      background: pharmacy.isOpen
                          ? AppColors.successBg
                          : AppColors.dangerBg,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _Stat(
                  icon: Icons.star_rounded,
                  color: AppColors.gold,
                  value: pharmacy.rating > 0
                      ? Fmt.digits(pharmacy.rating.toStringAsFixed(1))
                      : '—',
                  label: 'التقييم',
                ),
              ),
              Container(width: 1, height: 36, color: AppColors.border),
              Expanded(
                child: _Stat(
                  icon: Icons.inventory_2_outlined,
                  color: AppColors.primary,
                  value: Fmt.digits(pharmacy.ordersCount),
                  label: 'إجمالي الطلبات',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  const _Stat({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
