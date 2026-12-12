import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../new_order/data/models/order_modal.dart';
import '../Cubit/income_cubit.dart';
import '../widgets/dialog_card_accepted.dart';
import '../widgets/dialog_card_regict.dart';

/// إجراءات الصيدلي على الطلب (قبول / رفض) — مستخدمة من القايمة ومن التفاصيل،
/// عشان يبقى فيه مسار واحد وكود واحد.
class OrderActions {
  OrderActions._();

  /// قبول: السعر + الوقت، وبعدها الطلب بيدخل مرحلة التجهيز (بالترتيب).
  /// بترجع true لو الصيدلي أكّد.
  static Future<bool?> accept(BuildContext context, IncomingOrderModel order) {
    final cubit = context.read<IncomeCubit>();
    return showAcceptOrderSheet(
      context,
      orderNumber: order.orderNumber,
      summary: order.details,
      onConfirm: (price, minutes) async {
        await cubit.acceptOrder(order.id, price, minutes);
        await cubit.prepareOrder(order.id);
      },
    );
  }

  /// رفض مع سبب. بترجع true لو تم الرفض.
  static Future<bool?> reject(BuildContext context, IncomingOrderModel order) {
    final cubit = context.read<IncomeCubit>();
    return showRejectOrderSheet(
      context,
      orderNumber: order.orderNumber,
      onConfirm: (reason) => cubit.rejectOrder(order.id, reason),
    );
  }
}
