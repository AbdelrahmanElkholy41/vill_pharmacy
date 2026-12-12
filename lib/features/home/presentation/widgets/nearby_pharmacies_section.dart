import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';
import '../../../../core/widget/toast_message.dart';
import '../cubit/pharmacy_near_cubit.dart';
import '../cubit/pharmacy_near_state.dart';
import 'location_error_card.dart';
import 'parmacy_card.dart';
import 'pharmacy_skeleton.dart';

/// قسم "صيدليات قريبة منك": عنوان + حالة الموقع + القايمة (تحميل / فاضي / خطأ / نجاح).
class NearbyPharmaciesSection extends StatelessWidget {
  final bool isGettingLocation;
  final String? locationMessage;
  final bool needsSettings;
  final VoidCallback onRetry;
  final VoidCallback onOpenSettings;

  const NearbyPharmaciesSection({
    super.key,
    required this.isGettingLocation,
    required this.locationMessage,
    required this.needsSettings,
    required this.onRetry,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          'صيدليات قريبة منك',
          trailing: isGettingLocation
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : IconButton(
                  tooltip: 'تحديث الصيدليات',
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded,
                      color: AppColors.primary),
                ),
        ),
        const SizedBox(height: 8),
        if (locationMessage != null)
          LocationErrorCard(
            message: locationMessage!,
            needsSettings: needsSettings,
            isLoading: isGettingLocation,
            onRetry: onRetry,
            onOpenSettings: onOpenSettings,
          )
        else if (isGettingLocation)
          const PharmacySkeleton()
        else
          _PharmaciesList(onRetry: onRetry),
      ],
    );
  }
}

class _PharmaciesList extends StatelessWidget {
  final VoidCallback onRetry;
  const _PharmaciesList({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PharmacyNearCubit, PharmacyNearState>(
      builder: (context, state) {
        if (state is PharmacyNearLoading) return const PharmacySkeleton();

        if (state is PharmacyNearSuccess) {
          if (state.pharmacies.isEmpty) {
            return const EmptyState(
              icon: Icons.storefront_outlined,
              title: 'مفيش صيدليات قريبة منك',
              subtitle:
                  'جرّب تحدّث الموقع، أو ابعت طلبك وهيوصل لأي صيدلية متاحة.',
            );
          }

          return Column(
            children: [
              for (final pharmacy in state.pharmacies) ...[
                PharmacyCard(pharmacy: pharmacy),
                const SizedBox(height: 10),
              ],
            ],
          );
        }

        if (state is PharmacyNearError) {
          return ErrorState(
            message: AppToast.getErrorMessage(state.message),
            onRetry: onRetry,
          );
        }

        return EmptyState(
          icon: Icons.my_location_rounded,
          title: 'حدّد موقعك',
          subtitle: 'عشان نعرض لك أقرب الصيدليات.',
          actionLabel: 'تحديد الموقع',
          onAction: onRetry,
        );
      },
    );
  }
}
