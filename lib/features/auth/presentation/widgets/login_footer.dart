import 'package:flutter/material.dart';

import '../../../../core/helpers/extensions.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/theme/app_colors.dart';

/// "ليس لديك حساب؟ إنشاء حساب جديد"
class LoginFooter extends StatelessWidget {
  const LoginFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TextButton(
          onPressed: () => context.pushNamed(Routes.registrationScreen),
          child: const Text(
            'إنشاء حساب جديد',
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const Text(
          'ليس لديك حساب؟',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
