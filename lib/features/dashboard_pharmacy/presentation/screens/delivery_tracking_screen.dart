import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/helpers/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';
import '../../../../core/widget/toast_message.dart';
import '../../data/modal/all_order_modal.dart';
import '../Cubit/all_order_cubit.dart';
import '../Cubit/all_order_state.dart';
import '../widgets/delivery_list.dart';

class DeliveryTrackingScreen extends StatelessWidget {
  const DeliveryTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AllOrderCubit, AllOrderState>(
      listener: (context, state) {
        if (state is AllOrderError) {
          AppToast.showError(context, state.message);
        }
      },
      builder: (context, state) {
        List<AllOrderModal> allItems = [];

        if (state is AllOrderSuccess) {
          allItems = state.orders;
        }

        final delivered =
            allItems
                .where((order) => order.status.toLowerCase() == 'delivered')
                .toList()
              ..sort(
                (a, b) => (b.deliveredAt ?? b.createdAt).compareTo(
                  a.deliveredAt ?? a.createdAt,
                ),
              );

        final onTheWay = allItems
            .where(
              (order) =>
                  order.status.toLowerCase() == 'accepted' ||
                  order.status.toLowerCase() == 'preparing',
            )
            .toList()
            .reversed
            .toList();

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
                bottom: TabBar(
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.textSecondary,
                  indicatorColor: AppColors.primary,
                  indicatorWeight: 3,
                  dividerColor: AppColors.border,
                  labelStyle: const TextStyle(
                    fontFamily: 'IBMPlexSansArabic',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                  unselectedLabelStyle: const TextStyle(
                    fontFamily: 'IBMPlexSansArabic',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  tabs: [
                    Tab(text: 'في الطريق (${Fmt.digits(onTheWay.length)})'),
                    Tab(text: 'تم التوصيل (${Fmt.digits(delivered.length)})'),
                  ],
                ),
              ),
              body: SafeArea(
                child: Builder(
                  builder: (context) {
                    if (state is AllOrderError) {
                      return ErrorState(
                        message: 'حصل خطأ أثناء تحميل الطلبات',
                        onRetry: () =>
                            context.read<AllOrderCubit>().getAllOrders(),
                      );
                    }

                    if (state is AllOrderLoading || state is AllOrderInitial) {
                      return const SkeletonList(count: 3, itemHeight: 170);
                    }

                    return TabBarView(
                      children: [
                        DeliveryList(
                          items: onTheWay,
                          emptyMessage: 'مفيش طلبات في الطريق دلوقتي',
                          emptyIcon: Icons.delivery_dining_outlined,
                        ),
                        DeliveryList(
                          items: delivered,
                          emptyMessage: 'مفيش طلبات اتسلمت لسه',
                          emptyIcon: Icons.check_circle_outline_rounded,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
