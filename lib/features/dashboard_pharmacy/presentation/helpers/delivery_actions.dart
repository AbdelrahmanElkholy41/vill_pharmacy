import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widget/toast_message.dart';
import '../../data/modal/all_order_modal.dart';
import '../Cubit/all_order_cubit.dart';
import '../widgets/confirm_delivered_sheet.dart';

/// إجراءات الصيدلي على طلبات التوصيل.
class DeliveryActions {
  DeliveryActions._();

  /// الصيدلي بيأكد إن الطلب وصل للعميل.
  static Future<void> confirmDelivered(
    BuildContext context,
    AllOrderModal order,
  ) async {
    final cubit = context.read<AllOrderCubit>();

    final done = await showConfirmDeliveredSheet(
      context,
      orderNumber: order.orderNumber,
      customerName: order.customer.fullName,
      price: order.price,
      onConfirm: () => cubit.markDelivered(order.id),
    );

    if (done == true && context.mounted) {
      AppToast.show(context, message: 'تم تأكيد تسليم الطلب');
    }
  }
}
