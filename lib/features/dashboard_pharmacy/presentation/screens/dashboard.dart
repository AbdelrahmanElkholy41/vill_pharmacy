import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';
import '../../../../core/widget/toast_message.dart';
import '../Cubit/income_cubit.dart';
import '../Cubit/income_state.dart';
import '../helpers/order_actions.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/incoming_orders_list.dart';
import '../widgets/pharmacist_nav_bar.dart';

/// لوحة الطلبات الواردة للصيدلي — بتختار العرض حسب الحالة وبس.
class PharmacyDashboardScreen extends StatelessWidget {
  final VoidCallback onBack;

  const PharmacyDashboardScreen({super.key, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        bottomNavigationBar: const PharmacistNavBar(),
        body: SafeArea(
          child: BlocConsumer<IncomeCubit, IncomeState>(
            listener: (context, state) {
              if (state is IncomeError) {
                AppToast.show(
                  context,
                  message: AppToast.getErrorMessage(state.message),
                  type: ToastType.error,
                );
              }
            },
            builder: (context, state) {
              if (state is IncomeSuccess) {
                return Column(
                  children: [
                    DashboardHeader(count: state.orders.length),
                    Expanded(
                      child: IncomingOrdersList(
                        orders: state.orders,
                        onRefresh: () => context
                            .read<IncomeCubit>()
                            .getOrders(showLoading: false),
                        onAccept: (order) =>
                            OrderActions.accept(context, order),
                        onReject: (order) =>
                            OrderActions.reject(context, order),
                      ),
                    ),
                  ],
                );
              }

              return Column(
                children: [
                  const DashboardHeader(count: null),
                  Expanded(
                    child: state is IncomeError
                        ? ErrorState(
                            message: 'حدث خطأ أثناء تحميل الطلبات',
                            onRetry: () {
                              context.read<IncomeCubit>()
                                ..getOrders()
                                ..startPolling();
                            },
                          )
                        : const SkeletonList(count: 3, itemHeight: 170),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
