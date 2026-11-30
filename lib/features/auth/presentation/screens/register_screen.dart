import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/helpers/extensions.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/toast_message.dart';

import '../Cubit/register_cubit.dart';
import '../Cubit/register_state.dart';
import '../widgets/register_form.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RegisterCubit, RegisterState>(
      listener: (context, state) {
        if (state is RegisterSuccess) {
          context.pushNamed(
            Routes.RoleGeta,
            arguments: state.response.user,
          );
        }

        if (state is RegisterError) {
          AppToast.show(context, message: AppToast.getErrorMessage(state.message), type: ToastType.error);
        }
      },
      builder: (context, state) {
        return const Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: AppColors.background,
            body: SafeArea(
              child: RegisterForm(),
            ),
          ),
        );
      },
    );
  }
}
