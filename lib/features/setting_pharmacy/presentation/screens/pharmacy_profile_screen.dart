import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';
import '../../../../core/widget/toast_message.dart';
import '../../../user_profile/presentation/widget/logout_buttom.dart';
import '../Cubit/register_pharmacy_cubit.dart';
import '../Cubit/register_pharmacy_state.dart';
import '../widgets/pharmacy_data.dart';
import '../widgets/pharmacy_header.dart';
import '../widgets/open_toggle_card.dart';
import '../widgets/setting_card.dart';

class PharmacyProfileScreen extends StatefulWidget {
  final VoidCallback? onLogout;

  const PharmacyProfileScreen({super.key, this.onLogout});

  @override
  State<PharmacyProfileScreen> createState() => _PharmacyProfileScreenState();
}

class _PharmacyProfileScreenState extends State<PharmacyProfileScreen> {
  bool _newOrderNotifications = false;
  bool _vibrateOnNewOrder = false;

  @override
  void initState() {
    super.initState();

    // جلب بيانات الصيدلية
    context.read<PharmacyCubit>().getPharmacy();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<PharmacyCubit, PharmacyState>(
        listener: (context, state) {
          if (state is PharmacyActionError) {
            AppToast.showError(context, state.message);
          } else if (state is PharmacyError) {
            AppToast.showError(context, state.message);
          }
        },
        builder: (context, state) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: _buildAppBar(context),
            body: SafeArea(
              child: Builder(
                builder: (context) {
                  if (state is PharmacyError) {
                    return ErrorState(
                      message: 'تعذر تحميل بيانات الصيدلية',
                      onRetry: () =>
                          context.read<PharmacyCubit>().getPharmacy(),
                    );
                  }

                  if (state is! PharmacySuccess) {
                    return const CenteredLoader();
                  }

                  final pharmacy = state.pharmacy;

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      PharmacyHeader(pharmacy: pharmacy),
                      const SizedBox(height: 12),
                      PharmacyOpenToggleCard(
                        isOpen: pharmacy.isOpen,
                        onChanged: (v) =>
                            context.read<PharmacyCubit>().pharmacyStatus(v),
                      ),
                      const SizedBox(height: 16),
                      PharmacyDataCard(pharmacy: pharmacy),
                      const SizedBox(height: 16),
                      SettingsCard(
                        newOrderNotifications: _newOrderNotifications,
                        vibrateOnNewOrder: _vibrateOnNewOrder,
                        pharmacyOpen: pharmacy.isOpen,
                        onNewOrderNotificationsChanged: (v) =>
                            setState(() => _newOrderNotifications = v),
                        onVibrateChanged: (v) =>
                            setState(() => _vibrateOnNewOrder = v),
                        onPharmacyOpenChanged: (v) =>
                            context.read<PharmacyCubit>().pharmacyStatus(v),
                      ),
                      const SizedBox(height: 24),
                      const LogoutButton(),
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      title: const Text('بروفايل الصيدلية'),
      leading: IconButton(
        tooltip: 'رجوع',
        icon: const Icon(Icons.arrow_back_rounded),
        onPressed: () => Navigator.of(context).maybePop(),
      ),
    );
  }
}
