import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';
import '../cubit/order_history_cubit.dart';
import '../cubit/order_history_stats.dart';
import '../widgets/my_orders_body.dart';

/// شاشة "طلباتي" للعميل — بتختار العرض حسب حالة الـ cubit.
class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  int _tab = 0;
  late final OrderHistoryCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<OrderHistoryCubit>()..startPolling();
  }

  @override
  void dispose() {
    _cubit.stopPolling();
    super.dispose();
  }

  // سحب للتحديث: من غير skeleton
  Future<void> _refreshOrders() => _cubit.getOrderHistory(showLoading: false);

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
                return MyOrdersBody(
                  orders: state.orders,
                  selectedTab: _tab,
                  onTabChanged: (i) => setState(() => _tab = i),
                  onRefresh: _refreshOrders,
                  onBackHome: () => Navigator.maybePop(context),
                );
              }

              return const SkeletonList(count: 4, itemHeight: 150);
            },
          ),
        ),
      ),
    );
  }
}
