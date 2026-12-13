import 'package:flutter/material.dart';

import '../../../../core/helpers/validators.dart';
import 'auth_text_field.dart';

class RegisterFields extends StatelessWidget {
  final TextEditingController name;
  final TextEditingController email;
  final TextEditingController phone;
  final TextEditingController password;
  final TextEditingController confirm;
  final TextEditingController address;
  final bool addressRequired;
  final String? Function(String?)? passwordValidator;
  final String? Function(String?)? confirmPasswordValidator;

  const RegisterFields({
    super.key,
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
    required this.confirm,
    required this.address,
    this.addressRequired = true,
    required this.passwordValidator,
    required this.confirmPasswordValidator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AuthTextField(
          label: 'الاسم الكامل',
          hint: 'أحمد محمد',
          controller: name,
          validator: Validators.name,
          prefixIcon: const Icon(Icons.person_outline),
        ),
        const SizedBox(height: 16),
        AuthTextField(
          label: 'البريد الإلكتروني',
          hint: 'example@email.com',
          controller: email,
          keyboardType: TextInputType.emailAddress,
          validator: Validators.email,
          prefixIcon: const Icon(Icons.email_outlined),
        ),
        const SizedBox(height: 16),
        AuthTextField(
          label: 'رقم الهاتف',
          hint: '01012345678',
          controller: phone,
          keyboardType: TextInputType.phone,
          validator: Validators.egyptianMobile,
          prefixIcon: const Icon(Icons.phone_outlined),
        ),
        const SizedBox(height: 16),
        AuthTextField(
          label: addressRequired ? 'عنوان التوصيل' : 'العنوان (اختياري)',
          hint: 'المدينة، الشارع، أقرب علامة مميزة',
          controller: address,
          validator: addressRequired ? Validators.address : null,
          prefixIcon: const Icon(Icons.home),
        ),
        const SizedBox(height: 16),
        AuthTextField(
          label: 'كلمة المرور',
          controller: password,
          isPassword: true,
          hint: '',
          validator: passwordValidator,
        ),
        const SizedBox(height: 16),
        AuthTextField(
          label: 'تأكيد كلمة المرور',
          controller: confirm,
          isPassword: true,
          hint: '',
          validator: confirmPasswordValidator,
        ),
      ],
    );
  }
}
