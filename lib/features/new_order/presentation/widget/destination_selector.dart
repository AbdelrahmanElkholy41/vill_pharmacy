import 'package:flutter/material.dart';

import 'destination_option.dart';
import 'pharmacy_picker.dart';

/// اختيار وجهة الطلب: كل الصيدليات القريبة، أو صيدلية بعينها.
class DestinationSelector extends StatelessWidget {
  final bool sendToAll;
  final String? selectedPharmacyId;
  final ValueChanged<bool> onSendToAllChanged;
  final ValueChanged<String> onPharmacySelected;

  const DestinationSelector({
    super.key,
    required this.sendToAll,
    required this.selectedPharmacyId,
    required this.onSendToAllChanged,
    required this.onPharmacySelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DestinationOption(
          icon: Icons.storefront_rounded,
          title: 'كل الصيدليات القريبة',
          subtitle: 'أسرع طريقة — أول صيدلية تقبل هتجهز طلبك',
          selected: sendToAll,
          onTap: () => onSendToAllChanged(true),
        ),
        const SizedBox(height: 10),
        DestinationOption(
          icon: Icons.person_pin_circle_outlined,
          title: 'صيدلية بعينها',
          subtitle: 'لو بتتعامل مع صيدلية معينة',
          selected: !sendToAll,
          onTap: () => onSendToAllChanged(false),
        ),
        if (!sendToAll) ...[
          const SizedBox(height: 12),
          PharmacyPicker(
            selectedId: selectedPharmacyId,
            onSelected: onPharmacySelected,
          ),
        ],
      ],
    );
  }
}
