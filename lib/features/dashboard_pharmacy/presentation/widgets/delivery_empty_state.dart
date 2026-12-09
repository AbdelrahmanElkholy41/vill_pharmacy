import 'package:flutter/material.dart';

import '../../../../core/widget/app_widgets.dart';

class DeliveryEmptyState extends StatelessWidget {
  final String message;
  final IconData icon;

  const DeliveryEmptyState({
    super.key,
    required this.message,
    this.icon = Icons.inventory_2_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyState(icon: icon, title: message);
  }
}
