import 'package:dio/dio.dart';
import 'package:pharmacy_app/features/auth/data/models/regester_request_modal.dart';

import '../../../../core/network/dio_client.dart';
import '../models/login_request_model.dart';
import '../models/login_response_modal.dart';
import 'auth_remote_data_source.dart';

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio dio;

  AuthRemoteDataSourceImpl(this.dio);

  @override
  Future<AuthResponseModel> login(LoginRequestModel request) async {
    final response = await dio.post(
      '${DioClient.baseUrl}/api/v1/auth/login',
      data: {
        'email': request.email,
        'password': request.password,
      },
    );

    return AuthResponseModel.fromJson(response.data);
  }

  @override
  Future<void> logout(String token) async {
    await dio.post(
      '${DioClient.baseUrl}api/v1/auth/logout',
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
        },
      ),
    );
  }

  @override
  Future<AuthResponseModel> register(registerRequestModel request) async {
    final response = await dio.post(
      '${DioClient.baseUrl}/api/v1/auth/register',
      data: {
        'fullName': request.fullName,
        'email': request.email,
        'password': request.password,
        'phone': request.phone,
        'role': request.role.name,
        'address': request.address,
      },
    );

    return AuthResponseModel.fromJson(response.data);
  }
}
