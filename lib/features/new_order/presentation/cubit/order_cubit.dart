import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widget/toast_message.dart';

import '../../data/models/order_modal.dart';
import '../../data/repositories/order_repository_impl.dart.dart';
import 'order_state.dart';

class OrderCubit extends Cubit<OrderState> {
  final OrderRepositoryImpl repository;

  OrderCubit(this.repository) : super(OrderInitial());

  Future<void> createOrder(CreateOrderRequestModel request) async {
    emit(OrderLoading());

    try {
      final order = await repository.createOrder(request);

      emit(OrderSuccess(order));
    } catch (e) {
      emit(
        OrderError(
          AppToast.getErrorMessage(
            e,
            fallback: 'تعذر إرسال طلبك الآن. تحقق من اتصالك وحاول مرة أخرى.',
          ),
        ),
      );
    }
  }
}
