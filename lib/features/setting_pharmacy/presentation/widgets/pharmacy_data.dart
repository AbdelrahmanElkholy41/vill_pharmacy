import 'package:flutter/material.dart';

import '../../../../core/helpers/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/pharmacy_modal.dart';
import 'section_card.dart';
import 'setting_card.dart';

/// بيانات الصيدلية (قراءة فقط).
class PharmacyDataCard extends StatelessWidget {
  final PharmacyModel pharmacy;
  const PharmacyDataCard({super.key, required this.pharmacy});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'بيانات الصيدلية',
      child: Column(
        children: [
          _DataRow(
            icon: Icons.storefront_outlined,
            label: 'اسم الصيدلية',
            value: pharmacy.name.ar,
          ),
          const InfoDivider(),
          _DataRow(
            icon: Icons.location_on_outlined,
            label: 'العنوان',
            value: pharmacy.address.ar,
          ),
          if (pharmacy.area.isNotEmpty) ...[
            const InfoDivider(),
            _DataRow(
              icon: Icons.map_outlined,
              label: 'المنطقة',
              value: pharmacy.area,
            ),
          ],
          if (pharmacy.phone.isNotEmpty) ...[
            const InfoDivider(),
            _DataRow(
              icon: Icons.phone_outlined,
              label: 'رقم الهاتف',
              value: Fmt.digits(pharmacy.phone),
            ),
          ],
        ],
      ),
    );
  }
}

class _DataRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DataRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value.isEmpty ? '—' : value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
