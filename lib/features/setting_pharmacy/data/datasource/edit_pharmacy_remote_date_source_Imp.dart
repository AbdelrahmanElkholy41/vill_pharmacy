import 'package:dio/dio.dart';
import 'package:pharmacy_app/features/auth/data/datasource/auth_local_data_source.dart';
import 'package:pharmacy_app/features/setting_pharmacy/data/models/pharmacy_modal.dart';

import '../../../../core/network/dio_client.dart';
import 'edit_pharmacy_remote_date_source.dart';

class EditPharmacyRemoteDataSourceImpl implements EditPharmacyRemoteDataSource {
  final Dio dio;
  final AuthLocalDataSource localDataSource;

  EditPharmacyRemoteDataSourceImpl(
    this.dio,
    this.localDataSource,
  );

  @override
  Future<PharmacyModel> registerPharmacy(
    RegisterPharmacyRequest request,
  ) async {
    final token = await localDataSource.getAccessToken();

    final response = await dio.post(
      '${DioClient.baseUrl}/api/v1/pharmacies/register',
      data: request.toJson(),
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      ),
    );

    return PharmacyModel.fromJson(response.data['data']);
  }

  @override
  Future<PharmacyModel> getPharmacy() async {
    final token = await localDataSource.getAccessToken();

    final response = await dio.get(
      '${DioClient.baseUrl}/api/v1/pharmacies/my',
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
        },
      ),
    );

    return PharmacyModel.fromJson(response.data['data']);
  }

  @override
  Future<void> pharmacyStatus(bool status) async {
    final token = await localDataSource.getAccessToken();

    await dio.patch(
      '${DioClient.baseUrl}/api/v1/pharmacies/my/open-status',
      data: {
        'isOpen': status,
      },
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
        },
      ),
    );
  }
}
