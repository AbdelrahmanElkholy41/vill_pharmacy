import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../home/presentation/screens/role_get.dart';
import '../../data/datasource/auth_local_data_source.dart';
import '../../data/datasource/auth_remote_data_source_impl.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/usecases/login_use_case.dart';
import '../Cubit/auth_cubit.dart';
import '../Cubit/login_cubit.dart';
import 'login.dart';

class AppStart extends StatelessWidget {
  final Dio dio;
  final AuthLocalDataSource localDataSource;

  const AppStart({
    super.key,
    required this.dio,
    required this.localDataSource,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (state is AuthAuthenticated) {
          return RoleGate(
            user: state.user,
            dio: dio,
            localDataSource: localDataSource,
          );
        }

        if (state is AuthUnauthenticated) {
          return BlocProvider(
            create: (_) => LoginCubit(
              LoginUseCase(
                AuthRepositoryImpl(
                  AuthRemoteDataSourceImpl(dio),
                  localDataSource,
                ),
              ),
            ),
            child: Login(),
          );
        }

        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        );
      },
    );
  }
}
