import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/helpers/extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../order_status/data/modal/order_history_customer.dart';
import '../../../order_status/presentation/cubit/order_history_cubit.dart';
import '../../../order_status/presentation/cubit/order_history_stats.dart';
import '../../../setting_pharmacy/presentation/widgets/logout_buttom.dart';
import '../../../setting_pharmacy/presentation/widgets/section_card.dart';
import '../widget/order_card.dart';
import '../widget/setting_card_user_profile.dart';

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
              _ProfileHeader(user: user),
              const SizedBox(height: 16),
              _PersonalInfoCard(user: user),
              const SizedBox(height: 16),
              const _PreviousOrdersCard(),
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

class _ProfileHeader extends StatelessWidget {
  final UserEntity user;
  const _ProfileHeader({required this.user});

  String get _initial {
    final t = user.name.trim();
    return t.isEmpty ? '؟' : String.fromCharCode(t.runes.first);
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Text(
              _initial,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const StatusPill(
                  label: 'عميل',
                  color: AppColors.primary,
                  background: AppColors.primaryLight,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PersonalInfoCard extends StatelessWidget {
  final UserEntity user;
  const _PersonalInfoCard({required this.user});

  @override
  Widget build(BuildContext context) {
    final hasAddress = user.address != null && user.address!.trim().isNotEmpty;
    return SectionCard(
      title: 'البيانات الشخصية',
      child: Column(
        children: [
          _InfoItem(
            icon: Icons.phone_outlined,
            label: 'رقم الهاتف',
            value: Fmt.digits(user.phone),
          ),
          const Divider(height: 8),
          _InfoItem(
            icon: Icons.location_on_outlined,
            label: 'العنوان',
            value: hasAddress ? user.address! : 'لم تضف عنوانًا بعد',
            muted: !hasAddress,
          ),
        ],
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool muted;

  const _InfoItem({
    required this.icon,
    required this.label,
    required this.value,
    this.muted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: muted ? AppColors.textMuted : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviousOrdersCard extends StatelessWidget {
  const _PreviousOrdersCard();

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'طلباتي السابقة',
      trailing: TextButton(
        onPressed: () => context.pushNamed(Routes.customerOrders),
        child: const Text('عرض الكل'),
      ),
      child: BlocBuilder<OrderHistoryCubit, OrderHistoryState>(
        builder: (context, state) {
          if (state is OrderHistoryLoading || state is OrderHistoryInitial) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          if (state is OrderHistoryFailure) {
            return Column(
              children: [
                const Text(
                  'تعذر تحميل الطلبات',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                TextButton(
                  onPressed: () =>
                      context.read<OrderHistoryCubit>().getOrderHistory(),
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            );
          }

          if (state is OrderHistorySuccess) {
            final delivered =
                state.orders
                    .where((o) => o.status == OrderStatus.delivered)
                    .toList()
                  ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
            final orders = delivered.take(3).toList();

            if (orders.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    'مفيش طلبات سابقة لسه',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              );
            }

            return Column(
              children: [
                for (var i = 0; i < orders.length; i++) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: OrderTile(order: orders[i]),
                  ),
                  if (i != orders.length - 1) const Divider(height: 1),
                ],
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
