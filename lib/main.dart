import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/network/dio_client.dart';
import 'core/routing/app_router.dart';
import 'core/routing/routes.dart';
import 'core/theme/app_theme.dart';

import 'features/auth/data/datasource/auth_local_data_source_impl.dart';
import 'features/auth/data/datasource/auth_remote_data_source_impl.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/usecases/logout_use_case.dart';
import 'features/auth/presentation/Cubit/auth_cubit.dart';
import 'features/auth/presentation/screens/app_start.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final authLocalDataSource = AuthLocalDataSourceImpl();
  final dioClient = DioClient(authLocalDataSource);
  final appRouter = AppRouter(
    authLocalDataSource: authLocalDataSource,
    dioClient: dioClient,
  );

  runApp(
    BlocProvider(
      create: (_) => AuthCubit(
        authLocalDataSource,
        LogoutUseCase(
          AuthRepositoryImpl(
            AuthRemoteDataSourceImpl(dioClient.dio),
            authLocalDataSource,
          ),
        ),
      )..checkAuth(),
      child: PharmacyApp(
        dio: dioClient.dio,
        localDataSource: authLocalDataSource,
        appRouter: appRouter,
      ),
    ),
  );
}

class PharmacyApp extends StatelessWidget {
  final Dio dio;
  final AuthLocalDataSourceImpl localDataSource;
  final AppRouter appRouter;

  const PharmacyApp({
    super.key,
    required this.dio,
    required this.localDataSource,
    required this.appRouter,
  });

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          title: 'صيدلية القرية',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.theme,
          home: AppStart(dio: dio, localDataSource: localDataSource),
          onGenerateRoute: appRouter.generateRoute,
        );
      },
    );
  }
}
