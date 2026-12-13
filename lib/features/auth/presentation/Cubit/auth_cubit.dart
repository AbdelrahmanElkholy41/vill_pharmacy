import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/datasource/auth_local_data_source.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/logout_use_case.dart';

part 'Auth_State.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthLocalDataSource localDataSource;
  final LogoutUseCase logoutUseCase;

  StreamSubscription<void>? _sessionSub;

  /// بيتنفذ قبل الخروج (وبينتظر عشان التوكن لسه صالح) — مثلًا إلغاء تسجيل
  /// الجهاز من الإشعارات عشان إشعارات الحساب ده مترحش لمستخدم تاني.
  final Future<void> Function()? onBeforeLogout;

  AuthCubit(
    this.localDataSource,
    this.logoutUseCase, {
    this.onBeforeLogout,
  }) : super(AuthInitial());

  /// لما الـ DioClient يبلّغ إن الجلسة انتهت (refresh token مرفوض)،
  /// نرجّع المستخدم لشاشة الدخول بدل ما يفضل يشوف أخطاء.
  void listenToSessionExpiry(Stream<void> expired) {
    _sessionSub?.cancel();
    _sessionSub = expired.listen((_) {
      if (!isClosed && state is! AuthUnauthenticated) {
        emit(AuthUnauthenticated());
      }
    });
  }

  @override
  Future<void> close() {
    _sessionSub?.cancel();
    return super.close();
  }

  void login(UserEntity user) {
    emit(AuthAuthenticated(user: user));
  }

  Future<void> logout() async {
    try {
      await onBeforeLogout?.call();
    } catch (_) {
      // best-effort: فشل إلغاء التسجيل مينفعش يمنع الخروج
    }
    await logoutUseCase();
    emit(AuthUnauthenticated());
  }

  Future<void> checkAuth() async {
    emit(AuthLoading());

    final token = await localDataSource.getAccessToken();

    final user = await localDataSource.getUser();

    if (token != null && token.isNotEmpty && user != null) {
      emit(AuthAuthenticated(user: user));
    } else {
      emit(AuthUnauthenticated());
    }
  }
}
