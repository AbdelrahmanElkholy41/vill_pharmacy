import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/helpers/extensions.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/Cubit/auth_cubit.dart';

/// زر تسجيل الخروج + تأكيد قبل التنفيذ.
class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key});

  static Future<void> confirmAndLogout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تسجيل الخروج'),
          content: const Text('متأكد إنك عايز تخرج من حسابك؟'),
          actionsAlignment: MainAxisAlignment.end,
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              child: const Text('خروج'),
            ),
          ],
        ),
      ),
    );

    if (ok != true || !context.mounted) return;

    await context.read<AuthCubit>().logout();
    if (context.mounted) {
      context.pushNamedAndRemoveUntil(
        Routes.login,
        predicate: (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => confirmAndLogout(context),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.danger,
          side: const BorderSide(color: AppColors.danger, width: 1.2),
        ),
        icon: const Icon(Icons.logout_rounded, size: 20),
        label: const Text('تسجيل الخروج'),
      ),
    );
  }
}
