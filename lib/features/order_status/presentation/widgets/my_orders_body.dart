import 'package:flutter/material.dart';

import '../../../../core/widget/app_widgets.dart';
import '../../data/modal/order_history_customer.dart';
import 'order_card.dart';
import 'orders_tabs.dart';
import 'pending_orders_banner.dart';

/// محتوى شاشة "طلباتي": ملخص + فلاتر + قايمة الكروت (أو حالة فاضية).
class MyOrdersBody extends StatelessWidget {
  final List<OrderHistoryModel> orders;
  final int selectedTab; // 0 = الكل، 1 = لسه موصلتش
  final ValueChanged<int> onTabChanged;
  final Future<void> Function() onRefresh;
  final VoidCallback onBackHome;

  const MyOrdersBody({
    super.key,
    required this.orders,
    required this.selectedTab,
    required this.onTabChanged,
    required this.onRefresh,
    required this.onBackHome,
  });

  @override
  Widget build(BuildContext context) {
    final all = [...orders]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    // "شغال" = بيدوّر أو في الطريق (المرفوض والمسلَّم مش شغالين)
    final pending = all
        .where((o) =>
            o.status == OrderStatus.searching ||
            o.status == OrderStatus.onTheWay)
        .toList();

    final visible = selectedTab == 0 ? all : pending;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          PendingOrdersBanner(pendingCount: pending.length),
          if (pending.isNotEmpty) const SizedBox(height: 16),
          OrdersTabs(
            selectedIndex: selectedTab,
            allCount: all.length,
            pendingCount: pending.length,
            onChanged: onTabChanged,
          ),
          const SizedBox(height: 16),
          if (visible.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 48),
              child: EmptyState(
                icon: Icons.receipt_long_outlined,
                title: selectedTab == 0
                    ? 'لسه ما طلبتش حاجة'
                    : 'مفيش طلبات شغالة',
                subtitle: selectedTab == 0
                    ? 'أول ما تبعت طلب هتلاقيه هنا وتتابعه خطوة بخطوة.'
                    : 'كل طلباتك وصلت. بالهنا والشفا!',
                actionLabel: selectedTab == 0 ? 'ارجع للرئيسية' : null,
                onAction: onBackHome,
              ),
            )
          else
            for (final order in visible) OrderCard(order: order),
        ],
      ),
    );
  }
}
