import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacy_app/core/helpers/extensions.dart';
import 'package:pharmacy_app/features/dashboard_pharmacy/presentation/Cubit/income_state.dart';

import '../../../../core/helpers/formatters.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';
import '../../../../core/widget/toast_message.dart';
import '../../../new_order/data/models/order_modal.dart';
import '../Cubit/income_cubit.dart';
import '../widgets/dashbordCard.dart';
import '../widgets/dialog_card_accepted.dart';
import '../widgets/dialog_card_regict.dart';

class PharmacyDashboardScreen extends StatelessWidget {
  final VoidCallback onBack;

  const PharmacyDashboardScreen({super.key, required this.onBack});

  // ── Actions ──────────────────────────────────────────────

  /// قبول: السعر + الوقت، وبعدها الطلب بيدخل مرحلة التجهيز.
  /// الاتنين بيتنفذوا بالترتيب (قبل كده كانوا بيتبعتوا مع بعض).
  Future<void> _accept(BuildContext context, IncomingOrderModel order) async {
    final cubit = context.read<IncomeCubit>();
    await showAcceptOrderSheet(
      context,
      orderNumber: order.orderNumber,
      summary: order.details,
      onConfirm: (price, minutes) async {
        await cubit.acceptOrder(order.id, price, minutes);
        await cubit.prepareOrder(order.id);
      },
    );
  }

  Future<void> _reject(BuildContext context, IncomingOrderModel order) async {
    final cubit = context.read<IncomeCubit>();
    await showRejectOrderSheet(
      context,
      orderNumber: order.orderNumber,
      onConfirm: (reason) => cubit.rejectOrder(order.id, reason),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        bottomNavigationBar: NavigationBar(
          selectedIndex: 0,
          onDestinationSelected: (index) {
            switch (index) {
              case 0:
                // إحنا بالفعل في الوارد
                break;
              case 1:
                context.pushNamed(Routes.deliveryTrackingScreen);
                break;
              case 2:
                context.pushNamed(Routes.pharmacyProfile);
                break;
            }
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.inbox_outlined),
              selectedIcon: Icon(Icons.inbox_rounded),
              label: 'الوارد',
            ),
            NavigationDestination(
              icon: Icon(Icons.delivery_dining_outlined),
              selectedIcon: Icon(Icons.delivery_dining_rounded),
              label: 'التوصيل',
            ),
            NavigationDestination(
              icon: Icon(Icons.storefront_outlined),
              selectedIcon: Icon(Icons.storefront_rounded),
              label: 'الصيدلية',
            ),
          ],
        ),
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
              if (state is IncomeError) {
                return Column(
                  children: [
                    const _Header(count: null),
                    Expanded(
                      child: ErrorState(
                        message: 'حدث خطأ أثناء تحميل الطلبات',
                        onRetry: () {
                          context.read<IncomeCubit>()
                            ..getOrders()
                            ..startPolling();
                        },
                      ),
                    ),
                  ],
                );
              }

              if (state is IncomeSuccess) {
                return _buildSuccess(context, state);
              }

              return Column(
                children: const [
                  _Header(count: null),
                  Expanded(child: SkeletonList(count: 3, itemHeight: 170)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSuccess(BuildContext context, IncomeSuccess state) {
    final orders = state.orders;

    return Column(
      children: [
        _Header(count: orders.length),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () =>
                context.read<IncomeCubit>().getOrders(showLoading: false),
            child: orders.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 80),
                      EmptyState(
                        icon: Icons.inbox_outlined,
                        title: 'مفيش طلبات جديدة',
                        subtitle: 'هتوصلك إشعارات أول ما يوصل طلب. الصفحة بتتحدث لوحدها.',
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
                        onAccept: () => _accept(context, order),
                        onReject: () => _reject(context, order),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  /// null = لسه بيحمّل / فيه خطأ
  final int? count;
  const _Header({required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'الطلبات الواردة',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          if (count != null && count! > 0)
            StatusPill(
              label: '${Fmt.digits(count!)} جديد',
              color: Colors.white,
              background: AppColors.primary,
            ),
        ],
      ),
    );
  }
}
