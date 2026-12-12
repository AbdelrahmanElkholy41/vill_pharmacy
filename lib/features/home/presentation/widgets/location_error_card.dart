import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';

/// كارت خطأ الموقع مع زر (إعادة المحاولة / فتح الإعدادات).
class LocationErrorCard extends StatelessWidget {
  final String message;
  final bool needsSettings;
  final bool isLoading;
  final VoidCallback onRetry;
  final VoidCallback onOpenSettings;

  const LocationErrorCard({
    super.key,
    required this.message,
    required this.needsSettings,
    required this.isLoading,
    required this.onRetry,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      borderColor: AppColors.warning.withOpacity(0.3),
      color: AppColors.warningBg,
      child: Column(
        children: [
          const Icon(Icons.location_off_outlined,
              color: AppColors.warning, size: 32),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              height: 1.6,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isLoading
                  ? null
                  : needsSettings
                      ? onOpenSettings
                      : onRetry,
              child: Text(needsSettings ? 'فتح الإعدادات' : 'إعادة المحاولة'),
            ),
          ),
        ],
      ),
    );
  }
}
