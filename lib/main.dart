import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/theme/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/network/dio_client.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';

import 'features/auth/data/datasource/auth_local_data_source_impl.dart';
import 'features/auth/data/datasource/auth_remote_data_source_impl.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/usecases/logout_use_case.dart';
import 'features/auth/presentation/Cubit/auth_cubit.dart';
import 'features/auth/presentation/screens/app_start.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  FirebaseMessaging.onBackgroundMessage(
    firebaseMessagingBackgroundHandler,
  );

  final authLocalDataSource = AuthLocalDataSourceImpl();
  final dioClient = DioClient(authLocalDataSource);
  final appRouter = AppRouter(
    authLocalDataSource: authLocalDataSource,
    dioClient: dioClient,
  );

  final messengerKey = GlobalKey<ScaffoldMessengerState>();

  // إشعارات والتطبيق مفتوح (أندرويد مبيعرضهاش لوحده)
  appRouter.notificationService.listenToForegroundMessages((title, body) {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    final text = [title, body].whereType<String>().join('\n');
    if (text.isEmpty) return;

    messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          duration: const Duration(seconds: 5),
        ),
      );
  });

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
        // نلغي تسجيل الجهاز من الإشعارات قبل الخروج
        onBeforeLogout: appRouter.notificationService.unregisterDevice,
      )
        ..listenToSessionExpiry(dioClient.onSessionExpired)
        ..checkAuth(),
      child: PharmacyApp(
        dio: dioClient.dio,
        localDataSource: authLocalDataSource,
        appRouter: appRouter,
        messengerKey: messengerKey,
      ),
    ),
  );
}

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage message,
    ) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  debugPrint('Background message: ${message.messageId}');
}
class PharmacyApp extends StatelessWidget {
  final Dio dio;
  final AuthLocalDataSourceImpl localDataSource;
  final AppRouter appRouter;
  final GlobalKey<ScaffoldMessengerState> messengerKey;

  const PharmacyApp({
    super.key,
    required this.dio,
    required this.localDataSource,
    required this.appRouter,
    required this.messengerKey,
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
          scaffoldMessengerKey: messengerKey,
          theme: AppTheme.theme,
          // اللغة العربية + RTL على مستوى التطبيق كله
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          // ريسبونسف: حد أقصى لتكبير الخط + عرض أقصى للمحتوى (تابلت/لاندسكيب)
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            return MediaQuery(
              data: mq.copyWith(
                textScaler: mq.textScaler.clamp(
                  minScaleFactor: 1.0,
                  maxScaleFactor: 1.3,
                ),
              ),
              child: ColoredBox(
                color: AppColors.background,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: child,
                  ),
                ),
              ),
            );
          },
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: AppStart(
            dio: dio,
            localDataSource: localDataSource,
            notificationService: appRouter.notificationService,
          ),
          onGenerateRoute: appRouter.generateRoute,
        );
      },
    );
  }
}
