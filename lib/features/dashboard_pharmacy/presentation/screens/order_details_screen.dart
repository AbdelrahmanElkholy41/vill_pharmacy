import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../new_order/data/models/order_modal.dart';
import '../Cubit/income_cubit.dart';
import '../widgets/dialog_card_accepted.dart';
import '../widgets/dialog_card_regict.dart';
import '../widgets/new_order_badge.dart';
import '../widgets/order_decision_bar.dart';
import '../widgets/order_info_card.dart';
import '../widgets/order_notes_card.dart';
import '../widgets/prescription_image_card.dart';

class OrderDetailsScreen extends StatelessWidget {
  final IncomingOrderModel order;
  const OrderDetailsScreen({super.key, required this.order});

  Future<void> _accept(BuildContext context) async {
    final cubit = context.read<IncomeCubit>();
    final done = await showAcceptOrderSheet(
      context,
      orderNumber: order.orderNumber,
      summary: order.details,
      onConfirm: (price, minutes) async {
        await cubit.acceptOrder(order.id, price, minutes);
        await cubit.prepareOrder(order.id);
      },
    );
    if (done == true && context.mounted) Navigator.of(context).pop();
  }

  Future<void> _reject(BuildContext context) async {
    final cubit = context.read<IncomeCubit>();
    final done = await showRejectOrderSheet(
      context,
      orderNumber: order.orderNumber,
      onConfirm: (reason) => cubit.rejectOrder(order.id, reason),
    );
    if (done == true && context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final customer = order.customer;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('تفاصيل الطلب'),
          leading: IconButton(
            tooltip: 'رجوع',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              const NewOrderBadge(),
              const SizedBox(height: 16),
              // الترتيب حسب أهمية القرار: الدواء ← الروشتة ← بيانات العميل
              OrderNotesCard(notes: order.details),
              if (order.hasPrescriptionImage ||
                  (order.prescriptionImage ?? '').isNotEmpty) ...[
                const SizedBox(height: 16),
                PrescriptionImageCard(imageUrl: order.prescriptionImage),
              ],
              const SizedBox(height: 16),
              OrderInfoCard(
                customerName: customer?.fullName ?? '',
                orderNumber: order.orderNumber,
                phone: customer?.phone ?? '',
                address: customer?.address ?? '',
              ),
            ],
          ),
        ),
        bottomNavigationBar: OrderDecisionBar(
          onAccept: () => _accept(context),
          // الرفض متاح للطلبات الموجهة للصيدلية فقط (زي القايمة)
          onReject: order.isTargeted ? () => _reject(context) : null,
        ),
      ),
    );
  }
}
