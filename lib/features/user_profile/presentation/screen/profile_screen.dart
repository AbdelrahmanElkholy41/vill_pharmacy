import 'package:flutter/material.dart';

import '../../../auth/domain/entities/user_entity.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../setting_pharmacy/presentation/widgets/logout_buttom.dart';
import '../widget/personal_info_card.dart';
import '../widget/previous_orders_card.dart';
import '../widget/profile_header.dart';
import '../widget/setting_card_user_profile.dart';

/// شاشة حساب العميل — تجميع الـ widgets فقط.
class ProfileScreen extends StatelessWidget {
  final UserEntity user;
  const ProfileScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('حسابي'),
          leading: IconButton(
            tooltip: 'رجوع',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              ProfileHeader(user: user),
              const SizedBox(height: 16),
              PersonalInfoCard(user: user),
              const SizedBox(height: 16),
              const PreviousOrdersCard(),
              const SizedBox(height: 16),
              const SettingsCard(),
              const SizedBox(height: 24),
              const LogoutButton(),
            ],
          ),
        ),
      ),
    );
  }
}
