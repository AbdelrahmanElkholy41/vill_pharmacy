import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';
import '../../../../core/widget/toast_message.dart';
import '../../data/modal/all_order_modal.dart';
import '../Cubit/all_order_cubit.dart';
import '../Cubit/all_order_state.dart';
import '../widgets/delivery_tab_bar.dart';
import '../widgets/delivery_tabs_view.dart';

/// متابعة التوصيل للصيدلي — تقسيم الطلبات لتابين وعرضهم.
class DeliveryTrackingScreen extends StatelessWidget {
  const DeliveryTrackingScreen({super.key});

  static bool _isOnTheWay(AllOrderModal o) {
    final s = o.status.toLowerCase();
    return s == 'accepted' || s == 'preparing';
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AllOrderCubit, AllOrderState>(
      listener: (context, state) {
        if (state is AllOrderError) {
          AppToast.showError(context, state.message);
        }
      },
      builder: (context, state) {
        final all = state is AllOrderSuccess ? state.orders : <AllOrderModal>[];

        final delivered = all
            .where((o) => o.status.toLowerCase() == 'delivered')
            .toList()
          ..sort((a, b) => (b.deliveredAt ?? b.createdAt)
              .compareTo(a.deliveredAt ?? a.createdAt));

        final onTheWay = all.where(_isOnTheWay).toList().reversed.toList();

        return Directionality(
          textDirection: TextDirection.rtl,
          child: DefaultTabController(
            length: 2,
            child: Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(
                title: const Text('متابعة التوصيل'),
                leading: IconButton(
                  tooltip: 'رجوع',
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                bottom: DeliveryTabBar(
                  onTheWayCount: onTheWay.length,
                  deliveredCount: delivered.length,
                ),
              ),
              body: SafeArea(child: _body(context, state, onTheWay, delivered)),
            ),
          ),
        );
      },
    );
  }

  Widget _body(
    BuildContext context,
    AllOrderState state,
    List<AllOrderModal> onTheWay,
    List<AllOrderModal> delivered,
  ) {
    if (state is AllOrderError) {
      return ErrorState(
        message: 'حصل خطأ أثناء تحميل الطلبات',
        onRetry: () => context.read<AllOrderCubit>().getAllOrders(),
      );
    }

    if (state is AllOrderLoading || state is AllOrderInitial) {
      return const SkeletonList(count: 3, itemHeight: 170);
    }

    return DeliveryTabsView(onTheWay: onTheWay, delivered: delivered);
  }
}
