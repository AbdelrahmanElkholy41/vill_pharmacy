import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/data/datasource/auth_local_data_source.dart';
import '../../../dashboard_pharmacy/presentation/Cubit/income_cubit.dart';
import '../../../dashboard_pharmacy/presentation/screens/dashboard.dart';
import '../../../new_order/data/datasource/remot_data_source_Imp.dart';
import '../../../new_order/data/repositories/order_repository_impl.dart.dart';

/// بيجهّز الـ IncomeCubit (جلب الطلبات + التحديث التلقائي) ويفتح لوحة الصيدلي.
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
      create: (_) => IncomeCubit(
        repository: OrderRepositoryImpl(
          OrderRemoteDataSourceImpl(dio, localDataSource),
        ),
      )
        ..getOrders()
        ..startPolling(),
      child: PharmacyDashboardScreen(
        onBack: () => Navigator.pop(context),
      ),
    );
  }
}
