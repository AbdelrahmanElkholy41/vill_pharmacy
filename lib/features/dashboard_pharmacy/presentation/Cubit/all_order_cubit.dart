import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacy_app/features/dashboard_pharmacy/data/repository/repositori_imp.dart';
import 'package:pharmacy_app/features/dashboard_pharmacy/presentation/Cubit/all_order_state.dart';

import '../../../../core/widget/toast_message.dart';

class AllOrderCubit extends Cubit<AllOrderState> {
  final RepositoriImp repositoriImp;

  Timer? _timer;
  bool _isFetching = false;

  AllOrderCubit({required this.repositoriImp}) : super(AllOrderInitial());

  void startPolling() {
    if (_timer != null) return;

    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      getAllOrders(showLoading: false);
    });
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

  /// [force]: بيتجاهل حماية "في تحميل شغال" (بعد تأكيد التسليم عشان القايمة
  /// تتحدث فورًا مش بعد التحديث الدوري).
  Future<void> getAllOrders({
    bool showLoading = true,
    bool force = false,
  }) async {
    if ((_isFetching && !force) || isClosed) return;

    _isFetching = true;

    if (showLoading) {
      emit(AllOrderLoading());
    }

    try {
      final orders = await repositoriImp.getAllOrders();

      if (!isClosed) {
        emit(AllOrderSuccess(orders));
      }
    } catch (e) {
      // التحديث الصامت لو فشل والقايمة معروضة، منمسحهاش بشاشة خطأ
      final keepCurrentList = !showLoading && state is AllOrderSuccess;
      if (!isClosed && !keepCurrentList) {
        emit(AllOrderError(AppToast.getErrorMessage(e)));
      }
    } finally {
      _isFetching = false;
    }
  }

  /// الصيدلي بيأكد تسليم الطلب. بترجع null لو نجح، أو رسالة الخطأ.
  /// (مبنعملش emit للخطأ هنا عشان القايمة المعروضة ما تتمسحش بشاشة خطأ.)
  Future<String?> markDelivered(String orderId) async {
    try {
      await repositoriImp.orderDelivered(orderId);
      await getAllOrders(showLoading: false, force: true);
      return null;
    } catch (e) {
      return AppToast.getErrorMessage(
        e,
        fallback: 'تعذر تأكيد التسليم. حاول مرة أخرى.',
      );
    }
  }
}
