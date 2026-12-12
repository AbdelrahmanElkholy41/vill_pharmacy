import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'Text_field.dart';
import 'section_card.dart';

/// قسم "بيانات الصيدلية": الاسم بالعربي والإنجليزي + الهاتف.
class PharmacyInfoSection extends StatelessWidget {
  final TextEditingController nameArController;
  final TextEditingController nameEnController;
  final TextEditingController phoneController;

  const PharmacyInfoSection({
    super.key,
    required this.nameArController,
    required this.nameEnController,
    required this.phoneController,
  });

  static String? phoneValidator(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'مطلوب';
    if (!RegExp(r'^[0-9+]{8,15}$').hasMatch(v)) {
      return 'رقم الهاتف غير صحيح';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'بيانات الصيدلية',
      child: Column(
        children: [
          const SizedBox(height: 8),
          LabeledField(
            label: 'اسم الصيدلية بالعربي',
            controller: nameArController,
            icon: Icons.storefront_outlined,
            hint: 'مثال: صيدلية النور',
          ),
          const SizedBox(height: 16),
          LabeledField(
            label: 'اسم الصيدلية بالإنجليزي',
            controller: nameEnController,
            icon: Icons.storefront_outlined,
            hint: 'Example: Al-Nour Pharmacy',
            textDirection: TextDirection.ltr,
          ),
          const SizedBox(height: 16),
          LabeledField(
            label: 'رقم الهاتف',
            controller: phoneController,
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
            ],
            validator: phoneValidator,
          ),
        ],
      ),
    );
  }
}
