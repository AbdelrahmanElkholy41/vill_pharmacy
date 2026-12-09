import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../auth/data/datasource/auth_local_data_source.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../dashboard_pharmacy/presentation/Cubit/income_cubit.dart';
import '../../../dashboard_pharmacy/presentation/screens/dashboard.dart';
import '../../../new_order/data/datasource/remot_data_source_Imp.dart';
import '../../../new_order/data/repositories/order_repository_impl.dart.dart';
import '../../../setting_pharmacy/data/datasource/edit_pharmacy_remote_date_source_Imp.dart';
import '../../../setting_pharmacy/data/repositories/pharmacy_repositories.dart';
import '../../../setting_pharmacy/presentation/Cubit/register_pharmacy_cubit.dart';
import '../../../setting_pharmacy/presentation/screens/pharmacy_edit_screen.dart';

import '../../data/dataSource/remot_data_source_imp.dart';
import '../../data/repositories/pharmacy_nearby_repository.dart';
import '../cubit/pharmacy_near_cubit.dart';
import 'customer_home.dart';

class RoleGate extends StatelessWidget {
  final UserEntity user;
  final Dio dio;
  final AuthLocalDataSource localDataSource;

  const RoleGate({
    super.key,
    required this.user,
    required this.dio,
    required this.localDataSource,
  });

  @override
  Widget build(BuildContext context) {
    switch (user.role) {
      // =========================
      // Customer
      // =========================

      case UserRole.customer:
        return BlocProvider(
          create: (_) => PharmacyNearCubit(
            PharmacyNearbyRepositoryImp(
              NearByPharmacyRemotDataSourceImp(dio, localDataSource),
            ),
          ),
          child: CustomerHomeScreen(
            onDashboard: () {},
            onNewOrder: () {},
            onTrack: () {},
            userRole: user.role,
            user: user,
          ),
        );

      // =========================
      // Pharmacist
      // =========================

      case UserRole.pharmacist:

        // عنده pharmacyId
        if (user.pharmacyId != null) {
          return PharmacistDashboardGate(
            dio: dio,
            localDataSource: localDataSource,
          );
        }

        // pharmacyId == null
        // نشوف هل عندنا Pharmacy محفوظة في الـ cache
        return PharmacistCacheGate(dio: dio, localDataSource: localDataSource);

      // =========================
      // Super Admin
      // =========================

      case UserRole.super_admin:
        // TODO: Handle this case.
        throw UnimplementedError();
    }
  }
}

// =====================================================
// Pharmacist Cache Gate
// =====================================================

class PharmacistCacheGate extends StatefulWidget {
  final Dio dio;
  final AuthLocalDataSource localDataSource;

  const PharmacistCacheGate({
    super.key,
    required this.dio,
    required this.localDataSource,
  });

  @override
  State<PharmacistCacheGate> createState() => _PharmacistCacheGateState();
}

class _PharmacistCacheGateState extends State<PharmacistCacheGate> {
  static const storage = FlutterSecureStorage();

  // الـ future بيتعمل مرة واحدة (مش مع كل build)
  late Future<bool> _future = _hasCachedPharmacy();

  Future<bool> _hasCachedPharmacy() async {
    final cachedPharmacy = await storage.read(key: 'pharmacy');

    // مجرد وجود Pharmacy في الـ cache
    // معناه إن الصيدلي عنده Pharmacy
    return cachedPharmacy != null;
  }

  /// بعد نجاح التسجيل: نعيد الفحص فيدخل على الداشبورد مباشرة.
  void _recheck() => setState(() => _future = _hasCachedPharmacy());

  Widget _registerScreen() {
    return BlocProvider(
      create: (_) => PharmacyCubit(
        repository: PharmacyRepositoryImpl(
          EditPharmacyRemoteDataSourceImpl(
            widget.dio,
            widget.localDataSource,
          ),
        ),
        storage: storage,
      ),
      child: PharmacyRegisterScreen(onRegistered: _recheck),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _future,
      builder: (context, snapshot) {
        // لسه بنقرأ من الـ storage
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const ColoredBox(
            color: Color(0xFFF6F8F7),
            child: Center(child: CupertinoActivityIndicator()),
          );
        }

        // Pharmacy موجودة في الـ cache
        if (snapshot.data == true) {
          return PharmacistDashboardGate(
            dio: widget.dio,
            localDataSource: widget.localDataSource,
          );
        }

        // مفيش Pharmacy في الـ cache (أو حصل خطأ في القراءة)
        return _registerScreen();
      },
    );
  }
}

// =====================================================
// Pharmacist Dashboard
// =====================================================

class PharmacistDashboardGate extends StatelessWidget {
  final Dio dio;
  final AuthLocalDataSource localDataSource;

  const PharmacistDashboardGate({
    super.key,
    required this.dio,
    required this.localDataSource,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          IncomeCubit(
              repository: OrderRepositoryImpl(
                OrderRemoteDataSourceImpl(dio, localDataSource),
              ),
            )
            ..getOrders()
            ..startPolling(),
      child: PharmacyDashboardScreen(
        onBack: () {
          Navigator.pop(context);
        },
      ),
    );
  }
}
