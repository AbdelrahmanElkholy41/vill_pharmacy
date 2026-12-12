import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';
import '../../../../core/widget/toast_message.dart';
import 'auth_text_field.dart';

/// حقول تسجيل الدخول + الزر. الـ controllers هنا (ومتخلصة في dispose).
class LoginForm extends StatefulWidget {
  final bool loading;
  final void Function(String email, String password) onSubmit;

  const LoginForm({
    super.key,
    required this.loading,
    required this.onSubmit,
  });

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;

    if (email.isEmpty || password.isEmpty) {
      AppToast.show(
        context,
        message: 'من فضلك أدخل البريد الإلكتروني وكلمة المرور',
        type: ToastType.warning,
      );
      return;
    }

    widget.onSubmit(email, password);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AuthTextField(
          label: 'البريد الإلكتروني',
          hint: 'example@email.com',
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          prefixIcon: const Icon(
            Icons.email_outlined,
            color: AppColors.textMuted,
            size: 20,
          ),
        ),
        const SizedBox(height: 20),
        AuthTextField(
          label: 'كلمة المرور',
          hint: '••••••••',
          controller: _passwordCtrl,
          isPassword: true,
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: AppButton(
            label: 'تسجيل الدخول',
            loading: widget.loading,
            onPressed: _submit,
          ),
        ),
      ],
    );
  }
}
