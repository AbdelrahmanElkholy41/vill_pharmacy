import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacy_app/core/helpers/extensions.dart';
import 'package:pharmacy_app/features/dashboard_pharmacy/presentation/Cubit/income_state.dart';
import 'package:pharmacy_app/features/dashboard_pharmacy/presentation/widgets/dialog_card_regict.dart';

import '../../../../core/routing/routes.dart';
import '../../../../core/widget/toast_message.dart';
import '../Cubit/income_cubit.dart';
import '../widgets/dashbordCard.dart';
import '../widgets/dialog_card_accepted.dart';

class PharmacyDashboardScreen extends StatelessWidget {
  final VoidCallback onBack;

  const PharmacyDashboardScreen({
    super.key,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: 0,
          type: BottomNavigationBarType.fixed,
          onTap: (index) {
            switch (index) {
              case 0:
                // إحنا بالفعل في الداشبورد
                break;

              case 1:
                context.pushNamed(Routes.deliveryTrackingScreen);
                break;

              case 2:
                context.pushNamed(Routes.pharmacyProfile);
                break;
            }
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'الرئيسية',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard),
              label: 'طلباتك',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.local_pharmacy),
              label: 'صيدلية',
            ),
          ],
        ),
        backgroundColor: const Color(0xFFF8FAFC),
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
              if (state is IncomeLoading) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (state is IncomeError) {
                return _buildError(context);
              }

              if (state is IncomeSuccess) {
                return _buildSuccess(context, state);
              }

              return const Center(
                child: CircularProgressIndicator(),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'لوحة تحكم الصيدلية',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                ),
              ),
              IconButton(
                onPressed: () {
                  context.pushNamed(
                    Routes.pharmacyProfile,
                  );
                },
                icon: const Icon(
                  Icons.local_pharmacy,
                  size: 24,
                ),
              ),
            ],
          ),
          const Text(
            'حدث خطأ أثناء تحميل الطلبات',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              context.read<IncomeCubit>()
                ..getOrders()
                ..startPolling();
            },
            child: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccess(
    BuildContext context,
    IncomeSuccess state,
  ) {
    final orders = state.orders;
    return Column(
      children: [
        // Header
        const Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            0,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'لوحة تحكم الصيدلية',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // Orders
        Expanded(
          child: orders.isEmpty
              ? _buildEmptyOrders()
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index];

                    return Padding(
                      padding: const EdgeInsets.only(
                        bottom: 14,
                      ),
                      child: DashboardOrderCard(
                        order: order,
                        onAccept: () {
                          final incomeCubit = context.read<IncomeCubit>();

                          showModalBottomSheet<void>(
                            context: context,
                            isScrollControlled: true,
                            useSafeArea: true,
                            backgroundColor: Colors.white,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(24),
                              ),
                            ),
                            builder: (_) => DialogCard(
                              orderNumber: order.orderNumber,
                              orderDetails: order.details,
                              onConfirm: (price, deliveryTime) {
                                incomeCubit.acceptOrder(
                                  order.id,
                                  price,
                                  deliveryTime,
                                );
                                incomeCubit.prepareOrder(order.id);
                              },
                            ),
                          );
                        },
                        onReject: () {
                          final incomeCubit = context.read<IncomeCubit>();

                          showDialog(
                            context: context,
                            builder: (_) {
                              return DialogCardRegict(
                                onConfirm: (reason) {
                                  incomeCubit.rejectOrder(order.id, reason);
                                },
                              );
                            },
                          );
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildEmptyOrders() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '📭',
            style: TextStyle(fontSize: 48),
          ),
          SizedBox(height: 12),
          Text(
            'لا توجد طلبات جديدة',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }
}
