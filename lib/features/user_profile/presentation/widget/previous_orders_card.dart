import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/helpers/extensions.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../order_status/data/modal/order_history_customer.dart';
import '../../../order_status/presentation/cubit/order_history_cubit.dart';
import '../../../order_status/presentation/cubit/order_history_stats.dart';
import '../../../setting_pharmacy/presentation/widgets/section_card.dart';
import 'order_card.dart';

/// آخر 3 طلبات اتسلمت (مع حالات التحميل والخطأ والفاضي).
class PreviousOrdersCard extends StatelessWidget {
  const PreviousOrdersCard({super.key});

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
