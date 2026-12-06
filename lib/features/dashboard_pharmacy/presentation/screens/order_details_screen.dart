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

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: _buildAppBar(context),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const NewOrderBadge(),
                const SizedBox(height: 16),
                OrderNotesCard(notes: order.details),
                if (order.prescriptionImage != null &&
                    order.prescriptionImage!.trim().isNotEmpty) ...[
                  const SizedBox(height: 16),
                  PrescriptionImageCard(imageUrl: order.prescriptionImage),
                ],
                const SizedBox(height: 16),
                OrderInfoCard(
                  customerName: order.customer?.fullName.trim().isNotEmpty == true
                      ? order.customer!.fullName
                      : 'غير متاح',
                  orderNumber: order.orderNumber,
                  address: order.customer?.address.trim().isNotEmpty == true
                      ? order.customer!.address
                      : 'سيظهر العنوان بعد قبول الطلب',
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: OrderDecisionBar(
          onAccept: () {
            final incomeCubit = context.read<IncomeCubit>();
            showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              useSafeArea: true,
              backgroundColor: Colors.white,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              builder: (_) => DialogCard(
                orderNumber: order.orderNumber,
                orderDetails: order.details,
                onConfirm: (price, deliveryTime) {
                  incomeCubit.acceptOrder(order.id, price, deliveryTime);
                },
              ),
            );
          },
          onReject: () {
            showDialog(
              context: context,
              builder: (_) => DialogCardRegict(
                onConfirm: (reason) =>
                    context.read<IncomeCubit>().rejectOrder(order.id, reason),
              ),
            );
          },
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      centerTitle: true,
      foregroundColor: AppColors.textPrimary,
      title: const Text(
        'تفاصيل الطلب',
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_forward, size: 22),
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      shape:
          const Border(bottom: BorderSide(color: AppColors.border, width: 1)),
    );
  }
}
