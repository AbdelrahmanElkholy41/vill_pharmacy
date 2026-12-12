import 'package:flutter/material.dart';

import '../../../../core/widget/app_widgets.dart';
import '../../../new_order/data/models/order_modal.dart';
import 'dashbordCard.dart';

/// قايمة الطلبات الواردة مع Pull-to-refresh وحالة فاضية.
class IncomingOrdersList extends StatelessWidget {
  final List<IncomingOrderModel> orders;
  final Future<void> Function() onRefresh;
  final void Function(IncomingOrderModel order) onAccept;
  final void Function(IncomingOrderModel order) onReject;

  const IncomingOrdersList({
    super.key,
    required this.orders,
    required this.onRefresh,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: orders.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 80),
                EmptyState(
                  icon: Icons.inbox_outlined,
                  title: 'مفيش طلبات جديدة',
                  subtitle:
                      'هتوصلك إشعارات أول ما يوصل طلب. الصفحة بتتحدث لوحدها.',
                ),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final order = orders[index];
                return DashboardOrderCard(
                  order: order,
                  onAccept: () => onAccept(order),
                  onReject: () => onReject(order),
                );
              },
            ),
    );
  }
}
