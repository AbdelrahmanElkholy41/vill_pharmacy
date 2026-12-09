import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../setting_pharmacy/data/models/pharmacy_modal.dart';

class PharmacyCard extends StatelessWidget {
  final PharmacyModel pharmacy;
  const PharmacyCard({super.key, required this.pharmacy});

  @override
  Widget build(BuildContext context) {
    final open = pharmacy.isOpen;
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: open ? AppColors.primaryLight : AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.local_pharmacy_rounded,
              color: open ? AppColors.primary : AppColors.textMuted,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pharmacy.name.ar,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 15,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 2),
                    Expanded(
                      child: Text(
                        pharmacy.area.isEmpty
                            ? 'العنوان غير متوفر'
                            : pharmacy.area,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    if (pharmacy.rating > 0) ...[
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.star_rounded,
                        size: 15,
                        color: AppColors.gold,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        Fmt.digits(pharmacy.rating.toStringAsFixed(1)),
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusPill(
            label: open ? 'مفتوح' : 'مغلق',
            color: open ? AppColors.success : AppColors.danger,
            background: open ? AppColors.successBg : AppColors.dangerBg,
          ),
        ],
      ),
    );
  }
}
