import 'package:flutter/material.dart';

/// حقل كتابة اسم الدواء والكمية.
class MedicineField extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onChanged;

  const MedicineField({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: 4,
      minLines: 3,
      maxLength: 400,
      textInputAction: TextInputAction.newline,
      onChanged: (_) => onChanged(),
      decoration: const InputDecoration(
        hintText: 'مثال: بانادول اكسترا، علبتين',
        helperText: 'اكتب الاسم والكمية لو تعرفها',
      ),
    );
  }
}
