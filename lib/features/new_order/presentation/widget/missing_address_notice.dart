import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/Cubit/auth_cubit.dart';

/// تنبيه لو حساب العميل مفيهوش عنوان توصيل (الصيدلي مش هيعرف يوصّل).
/// مش بيمنع الإرسال، بس بيحذّر. بيختفي لوحده لو في عنوان.
class MissingAddressNotice extends StatelessWidget {
  const MissingAddressNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthCubit>().state;

    if (state is! AuthAuthenticated) return const SizedBox.shrink();

    final user = state.user;
    final hasAddress = (user.address ?? '').trim().isNotEmpty;

    if (user.role != UserRole.customer || hasAddress) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warningBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.location_off_outlined, color: AppColors.warning),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'حسابك مفيهوش عنوان توصيل، فالصيدلي مش هيعرف يوصّلك الطلب. '
              'أضف عنوانك عن طريق خدمة العملاء، أو أنشئ حسابًا بعنوان.',
              style: TextStyle(
                fontSize: 13,
                height: 1.6,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
