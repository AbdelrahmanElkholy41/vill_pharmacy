import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';
import '../../../setting_pharmacy/presentation/widgets/logout_buttom.dart';

/// شاشة بديلة لأي دور مش مدعوم في التطبيق (بدل ما التطبيق يكرّش).
class UnsupportedRoleView extends StatelessWidget {
  const UnsupportedRoleView({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              const Expanded(
                child: EmptyState(
                  icon: Icons.admin_panel_settings_outlined,
                  title: 'هذا الحساب غير مدعوم في التطبيق',
                  subtitle: 'استخدم لوحة التحكم على الويب، أو سجّل الدخول بحساب آخر.',
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(16),
                child: LogoutButton(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
