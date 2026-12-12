import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/widget/toast_message.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/login_use_case.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  final LoginUseCase loginUseCase;

  LoginCubit(this.loginUseCase) : super(LoginInitial());

  Future<void> login({required String email, required String password}) async {
    emit(LoginLoading());

    try {
      final response = await loginUseCase(
        LoginEntity(email: email, password: password),
      );

      emit(LoginSuccess(response));
    } catch (e, stackTrace) {
      debugPrint('LOGIN ERROR: $e');
      debugPrint('LOGIN STACKTRACE: $stackTrace');

      emit(LoginError(AppToast.getErrorMessage(
        e,
        // 401 هنا = بيانات الدخول غلط، مش انتهاء جلسة
        unauthorized: 'البريد الإلكتروني أو كلمة المرور غير صحيحة.',
      )));
    }
  }
}
