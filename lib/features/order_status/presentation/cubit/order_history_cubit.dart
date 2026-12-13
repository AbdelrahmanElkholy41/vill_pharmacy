import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacy_app/core/widget/toast_message.dart';
import 'package:pharmacy_app/features/order_status/data/repoistory/order_history_repoistory.dart';

import '../../../../core/config/app_config.dart';
import 'order_history_stats.dart';

class OrderHistoryCubit extends Cubit<OrderHistoryState> {
  final OrderHistoryRepoistory historyRepoistory;
  OrderHistoryCubit(this.historyRepoistory)
    : super(const OrderHistoryInitial());

  Timer? _timer;
  bool _isFetching = false;

  /// [showLoading]: false = تحديث صامت (من غير skeleton).
  Future<void> getOrderHistory({bool showLoading = true}) async {
    if (_isFetching || isClosed) return;
    _isFetching = true;

    if (showLoading) emit(const OrderHistoryLoading());

    try {
      final orders = await historyRepoistory.getOrderHistory();
      if (!isClosed) emit(OrderHistorySuccess(orders: orders, stats: const {}));
    } catch (e) {
      // التحديث الصامت لو فشل والقايمة معروضة، منمسحهاش بشاشة خطأ
      final keepCurrentList = !showLoading && state is OrderHistorySuccess;
      if (!isClosed && !keepCurrentList) {
        emit(
          OrderHistoryFailure(
            AppToast.getErrorMessage(
              e,
              fallback: 'تعذر تحميل سجل الطلبات. حاول مرة أخرى.',
            ),
          ),
        );
      }
    } finally {
      _isFetching = false;
    }
  }

  /// تحديث تلقائي عشان العميل يشوف قبول طلبه من غير ما يسحب للتحديث.
  void startPolling() {
    if (_timer != null) return;
    _timer = Timer.periodic(
      AppConfig.customerPollInterval,
      (_) => getOrderHistory(showLoading: false),
    );
  }

  void stopPolling() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  Future<void> close() {
    stopPolling();
    return super.close();
  }
}
