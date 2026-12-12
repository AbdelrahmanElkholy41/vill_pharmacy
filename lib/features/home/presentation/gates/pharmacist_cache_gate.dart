import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../auth/data/datasource/auth_local_data_source.dart';
import '../../../setting_pharmacy/data/datasource/edit_pharmacy_remote_date_source_Imp.dart';
import '../../../setting_pharmacy/data/repositories/pharmacy_repositories.dart';
import '../../../setting_pharmacy/presentation/Cubit/register_pharmacy_cubit.dart';
import '../../../setting_pharmacy/presentation/screens/pharmacy_edit_screen.dart';
import 'pharmacist_dashboard_gate.dart';

/// بيقرر: لو في صيدلية محفوظة → الداشبورد، وإلا → شاشة تسجيل الصيدلية.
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

  /// مجرد وجود Pharmacy في الـ cache معناه إن الصيدلي عنده Pharmacy
  Future<bool> _hasCachedPharmacy() async =>
      (await storage.read(key: 'pharmacy')) != null;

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
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const ColoredBox(
            color: Color(0xFFF6F8F7),
            child: Center(child: CupertinoActivityIndicator()),
          );
        }

        if (snapshot.data == true) {
          return PharmacistDashboardGate(
            dio: widget.dio,
            localDataSource: widget.localDataSource,
          );
        }

        // مفيش صيدلية محفوظة (أو حصل خطأ في القراءة)
        return _registerScreen();
      },
    );
  }
}
