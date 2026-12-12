import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';
import '../../../../core/widget/toast_message.dart';
import '../../../home/presentation/cubit/pharmacy_near_cubit.dart';
import '../../../home/presentation/cubit/pharmacy_near_state.dart';
import 'pharmacy_option.dart';

/// قايمة الصيدليات القريبة للاختيار (تحميل / خطأ / فاضي / قايمة).
class PharmacyPicker extends StatelessWidget {
  final String? selectedId;
  final ValueChanged<String> onSelected;

  const PharmacyPicker({
    super.key,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PharmacyNearCubit, PharmacyNearState>(
      builder: (context, state) {
        if (state is PharmacyNearLoading) {
          return const SizedBox(
            height: 160,
            child: SkeletonList(count: 2, itemHeight: 64),
          );
        }

        if (state is PharmacyNearError) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              AppToast.getErrorMessage(state.message),
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.danger),
            ),
          );
        }

        final pharmacies =
            state is PharmacyNearSuccess ? state.pharmacies : const [];

        if (pharmacies.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'مفيش صيدليات قريبة منك دلوقتي',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          );
        }

        return Column(
          children: [
            for (final p in pharmacies) ...[
              PharmacyOption(
                name: p.name.ar,
                area: p.area,
                isOpen: p.isOpen,
                selected: selectedId == p.id,
                onTap: p.isOpen ? () => onSelected(p.id) : null,
              ),
              const SizedBox(height: 8),
            ],
          ],
        );
      },
    );
  }
}
