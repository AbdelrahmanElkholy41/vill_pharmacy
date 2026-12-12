import 'package:flutter/material.dart';

import '../../../../core/helpers/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import 'section_card.dart';

/// حالات تحديد موقع الصيدلية.
enum LocationStatus { loading, ready, failed }

/// كارت موقع الصيدلية: بيحدد / تم التحديد / فشل (مع إعادة المحاولة أو الإعدادات).
class PharmacyLocationCard extends StatelessWidget {
  final LocationStatus status;
  final double? lat;
  final double? lng;
  final String? message;
  final bool needsSettings;
  final VoidCallback onRetry;
  final VoidCallback onOpenSettings;

  const PharmacyLocationCard({
    super.key,
    required this.status,
    required this.lat,
    required this.lng,
    required this.message,
    required this.needsSettings,
    required this.onRetry,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'موقع الصيدلية',
      child: switch (status) {
        LocationStatus.loading => const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Row(
              children: [
                SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.4),
                ),
                SizedBox(width: 14),
                Text('بنحدد موقعك...'),
              ],
            ),
          ),
        LocationStatus.ready => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.check_circle_rounded,
                      color: AppColors.success),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'تم تحديد موقع الصيدلية',
                      style: TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.my_location_rounded, size: 18),
                    label: const Text('تحديث'),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'يفضّل تسجّل وإنت واقف في الصيدلية عشان الموقع يبقى دقيق.',
                style: TextStyle(
                    fontSize: 12.5,
                    height: 1.5,
                    color: AppColors.textSecondary),
              ),
              if (lat != null && lng != null) ...[
                const SizedBox(height: 8),
                Text(
                  '${Fmt.digits(lat!.toStringAsFixed(5))} ، ${Fmt.digits(lng!.toStringAsFixed(5))}',
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textMuted),
                ),
              ],
            ],
          ),
        LocationStatus.failed => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.location_off_outlined,
                      color: AppColors.warning),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      message ?? 'تعذر تحديد الموقع',
                      style: const TextStyle(fontSize: 14, height: 1.6),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: needsSettings ? onOpenSettings : onRetry,
                  icon: Icon(
                    needsSettings
                        ? Icons.settings_outlined
                        : Icons.refresh_rounded,
                    size: 18,
                  ),
                  label: Text(needsSettings ? 'فتح الإعدادات' : 'إعادة المحاولة'),
                ),
              ),
              if (needsSettings) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: onRetry,
                    child: const Text('رجعت من الإعدادات — حاول تاني'),
                  ),
                ),
              ],
            ],
          ),
      },
    );
  }
}
