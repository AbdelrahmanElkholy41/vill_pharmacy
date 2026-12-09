import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';
import '../../data/modal/order_history_customer.dart';
import '../cubit/order_history_cubit.dart';
import '../cubit/order_history_stats.dart';
import '../widgets/order_card.dart';
import '../widgets/orders_tabs.dart';
import '../widgets/pending_orders_banner.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  int _tab = 0;

  Future<void> _refreshOrders() async {
    await context.read<OrderHistoryCubit>().getOrderHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('طلباتي'),
          leading: IconButton(
            tooltip: 'رجوع',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.maybePop(context),
          ),
        ),
        body: SafeArea(
          child: BlocBuilder<OrderHistoryCubit, OrderHistoryState>(
            builder: (context, state) {
              if (state is OrderHistoryFailure) {
                return ErrorState(
                  message: 'تعذر تحميل الطلبات',
                  onRetry: _refreshOrders,
                );
              }

              if (state is OrderHistorySuccess) {
                return _buildOrdersContent(state);
              }

              return const SkeletonList(count: 4, itemHeight: 150);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildOrdersContent(OrderHistorySuccess state) {
    final all = [...state.orders]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    // "شغال" = بيدوّر أو في الطريق (المرفوض والمسلَّم مش شغالين)
    final pending = all
        .where((order) =>
            order.status == OrderStatus.searching ||
            order.status == OrderStatus.onTheWay)
        .toList();
    final visible = _tab == 0 ? all : pending;

    return RefreshIndicator(
      onRefresh: _refreshOrders,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          PendingOrdersBanner(pendingCount: pending.length),
          if (pending.isNotEmpty) const SizedBox(height: 16),
          OrdersTabs(
            selectedIndex: _tab,
            allCount: all.length,
            pendingCount: pending.length,
            onChanged: (index) => setState(() => _tab = index),
          ),
          const SizedBox(height: 16),
          if (visible.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 48),
              child: EmptyState(
                icon: Icons.receipt_long_outlined,
                title: _tab == 0 ? 'لسه ما طلبتش حاجة' : 'مفيش طلبات شغالة',
                subtitle: _tab == 0
                    ? 'أول ما تبعت طلب هتلاقيه هنا وتتابعه خطوة بخطوة.'
                    : 'كل طلباتك وصلت. بالهنا والشفا!',
                actionLabel: _tab == 0 ? 'ارجع للرئيسية' : null,
                onAction: () => Navigator.maybePop(context),
              ),
            )
          else
            for (final order in visible) OrderCard(order: order),
        ],
      ),
    );
  }
}
