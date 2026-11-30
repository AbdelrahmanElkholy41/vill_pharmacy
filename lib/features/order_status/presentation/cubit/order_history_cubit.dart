import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacy_app/core/widget/toast_message.dart';
import 'package:pharmacy_app/features/order_status/data/repoistory/order_history_repoistory.dart';

import 'order_history_stats.dart';

class OrderHistoryCubit extends Cubit<OrderHistoryState> {
  final OrderHistoryRepoistory historyRepoistory;
  OrderHistoryCubit(this.historyRepoistory)
      : super(const OrderHistoryInitial());

  Future<void> getOrderHistory() async {
    emit(const OrderHistoryLoading());

    try {
      final orders = await historyRepoistory.getOrderHistory();

      emit(
        OrderHistorySuccess(
          orders: orders,
          stats: const {},
        ),
      );
    } catch (e) {
      emit(
        OrderHistoryFailure(
          AppToast.getErrorMessage(
            e,
            fallback: 'تعذر تحميل سجل الطلبات. حاول مرة أخرى.',
          ),
        ),
      );
    }
  }
}