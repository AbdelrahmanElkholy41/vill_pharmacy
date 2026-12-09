import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/helpers/extensions.dart';
import '../../../../core/notification/notification_service.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/toast_message.dart';
import '../Cubit/auth_cubit.dart';
import '../Cubit/login_cubit.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_text_field.dart';

class Login extends StatelessWidget {
  Login({super.key, required this.notificationService});

  final NotificationService notificationService;

  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoginCubit, LoginState>(
      listener: (context, state) async {
        if (state is LoginError) {
          AppToast.show(
            context,
            message: AppToast.getErrorMessage(state.message),
            type: ToastType.error,
          );
        }

        if (state is LoginSuccess) {
          final user = state.response.user;

          context.read<AuthCubit>().login(user);

          try {
            await notificationService.registerDevice();
          } catch (e) {
            debugPrint('Notification registration failed: ${e.runtimeType}');
          }

          if (!context.mounted) return;

          context.pushNamed(Routes.RoleGeta, arguments: user);
        }
      },
      builder: (context, state) {
        return Scaffold(
          body: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              backgroundColor: AppColors.background,
              body: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Form(
                    child: Column(
                      children: [
                        const SizedBox(height: 40),
                        const AuthHeader(
                          title: 'مرحباً بعودتك',
                          subtitle: 'سجّل دخولك للمتابعة',
                        ),
                        const SizedBox(height: 12),
                        // hint card

                        const SizedBox(height: 28),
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
                          child: ElevatedButton(
                            onPressed: state is LoginLoading
                                ? null
                                : () {
                                    context.read<LoginCubit>().login(
                                      email: _emailCtrl.text,
                                      password: _passwordCtrl.text,
                                    );
                                  },
                            child: state is LoginLoading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.4,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text('تسجيل الدخول'),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            TextButton(
                              onPressed: () {
                                context.pushNamed(Routes.registrationScreen);
                              },
                              child: const Text(
                                'إنشاء حساب جديد',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const Text(
                              'ليس لديك حساب؟',
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
