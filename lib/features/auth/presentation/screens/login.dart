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
import '../widgets/login_footer.dart';
import '../widgets/login_form.dart';

/// شاشة تسجيل الدخول — بتتعامل مع نتيجة الـ LoginCubit وبتجمّع الـ widgets.
class Login extends StatelessWidget {
  const Login({super.key, required this.notificationService});

  final NotificationService notificationService;

  Future<void> _onState(BuildContext context, LoginState state) async {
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
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoginCubit, LoginState>(
      listener: _onState,
      builder: (context, state) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: AppColors.background,
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                    const AuthHeader(
                      title: 'مرحباً بعودتك',
                      subtitle: 'سجّل دخولك للمتابعة',
                    ),
                    const SizedBox(height: 40),
                    LoginForm(
                      loading: state is LoginLoading,
                      onSubmit: (email, password) =>
                          context.read<LoginCubit>().login(
                                email: email,
                                password: password,
                              ),
                    ),
                    const SizedBox(height: 24),
                    const LoginFooter(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
