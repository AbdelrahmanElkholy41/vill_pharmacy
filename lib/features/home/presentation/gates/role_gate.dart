import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/data/datasource/auth_local_data_source.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../data/dataSource/remot_data_source_imp.dart';
import '../../data/repositories/pharmacy_nearby_repository.dart';
import '../cubit/pharmacy_near_cubit.dart';
import '../screens/customer_home.dart';
import '../widgets/unsupported_role_view.dart';
import 'pharmacist_cache_gate.dart';
import 'pharmacist_dashboard_gate.dart';

/// بيوجّه المستخدم حسب الدور: عميل / صيدلي / غير مدعوم.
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

      case UserRole.pharmacist:
        // عنده pharmacyId → الداشبورد مباشرة
        if (user.pharmacyId != null) {
          return PharmacistDashboardGate(
            dio: dio,
            localDataSource: localDataSource,
          );
        }
        // مفيش pharmacyId → نشوف الـ cache
        return PharmacistCacheGate(dio: dio, localDataSource: localDataSource);

      case UserRole.super_admin:
        return const UnsupportedRoleView();
    }
  }
}
