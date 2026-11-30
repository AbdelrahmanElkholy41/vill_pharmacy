import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/features/auth/domain/entities/user_entity.dart';
import 'package:pharmacy_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:pharmacy_app/features/auth/domain/usecases/login_use_case.dart';
import 'package:pharmacy_app/features/auth/presentation/Cubit/login_cubit.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.loginResult, this.loginError});

  final AuthResponseEntity? loginResult;
  final Object? loginError;

  @override
  Future<AuthResponseEntity> login(LoginEntity request) async {
    if (loginError != null) throw loginError!;
    return loginResult!;
  }

  @override
  Future<AuthResponseEntity> register(RegisterEntity request) async {
    throw UnimplementedError();
  }

  @override
  Future<void> logout() async {}
}

AuthResponseEntity sampleResponse() => AuthResponseEntity(
  user: const UserEntity(
    id: 'user-1',
    email: 'customer@example.com',
    name: 'Test User',
    phone: '01000000000',
    role: UserRole.customer,
  ),
  accessToken: 'access-token',
  refreshToken: 'refresh-token',
);

void main() {
  group('LoginCubit', () {
    test('starts with LoginInitial', () async {
      final cubit = LoginCubit(
        LoginUseCase(
          FakeAuthRepository(loginResult: sampleResponse()),
        ),
      );

      expect(cubit.state, isA<LoginInitial>());

      await cubit.close();
    });

    test('emits loading then success when login succeeds', () async {
      final response = sampleResponse();

      final cubit = LoginCubit(
        LoginUseCase(
          FakeAuthRepository(loginResult: response),
        ),
      );

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([
          isA<LoginLoading>(),
          isA<LoginSuccess>()
              .having((state) => state.response, 'response', same(response)),
        ]),
      );

      await cubit.login(
        email: 'customer@example.com',
        password: 'password123',
      );

      await expectation;
      await cubit.close();
    });

    test('emits loading then error when login fails', () async {
      final cubit = LoginCubit(
        LoginUseCase(
          FakeAuthRepository(
            loginError: Exception('Login failed'),
          ),
        ),
      );

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([
          isA<LoginLoading>(),
          isA<LoginError>().having(
                (state) => state.message,
            'message',
            isNotEmpty,
          ),
        ]),
      );

      await cubit.login(
        email: 'customer@example.com',
        password: 'wrong-password',
      );

      await expectation;
      await cubit.close();
    });
  });
}