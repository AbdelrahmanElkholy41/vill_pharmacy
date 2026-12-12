import 'package:flutter/material.dart';

import 'Text_field.dart';
import 'section_card.dart';

/// قسم "العنوان": المنطقة + العنوان بالعربي والإنجليزي.
class PharmacyAddressSection extends StatelessWidget {
  final TextEditingController areaController;
  final TextEditingController addressArController;
  final TextEditingController addressEnController;

  const PharmacyAddressSection({
    super.key,
    required this.areaController,
    required this.addressArController,
    required this.addressEnController,
  });

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'العنوان',
      child: Column(
        children: [
          const SizedBox(height: 8),
          LabeledField(
            label: 'المنطقة',
            controller: areaController,
            icon: Icons.map_outlined,
            hint: 'مثال: وسط البلد',
          ),
          const SizedBox(height: 16),
          LabeledField(
            label: 'العنوان بالعربي',
            controller: addressArController,
            icon: Icons.location_on_outlined,
            maxLines: 2,
            hint: 'الشارع، أقرب علامة مميزة',
          ),
          const SizedBox(height: 16),
          LabeledField(
            label: 'العنوان بالإنجليزي',
            controller: addressEnController,
            icon: Icons.location_on_outlined,
            maxLines: 2,
            textDirection: TextDirection.ltr,
            hint: 'Street, nearest landmark',
          ),
        ],
      ),
    );
  }
}
