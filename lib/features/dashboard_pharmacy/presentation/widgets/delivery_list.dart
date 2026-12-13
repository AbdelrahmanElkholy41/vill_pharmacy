import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/modal/all_order_modal.dart';
import '../Cubit/all_order_cubit.dart';
import 'delivery_empty_state.dart';
import '../helpers/delivery_actions.dart';
import 'status_card.dart';

class DeliveryList extends StatelessWidget {
  final List<AllOrderModal>? items;
  final String emptyMessage;
  final IconData emptyIcon;

  const DeliveryList({
    super.key,
    required this.items,
    required this.emptyMessage,
    this.emptyIcon = Icons.inventory_2_outlined,
  });

  @override
  Widget build(BuildContext context) {
    final list = items ?? const <AllOrderModal>[];

    return RefreshIndicator(
      onRefresh: () =>
          context.read<AllOrderCubit>().getAllOrders(showLoading: false),
      child: list.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 80),
                DeliveryEmptyState(message: emptyMessage, icon: emptyIcon),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) => StatusCard(
                order: list[i],
                onMarkDelivered: () =>
                    DeliveryActions.confirmDelivered(context, list[i]),
              ),
            ),
    );
  }
}
