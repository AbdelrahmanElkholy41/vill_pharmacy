
import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';

abstract class NotificationRemoteDataSource {
  Future<void> registerDevice({
    required String token,
    required String deviceId,
    required String platform,
  });

  Future<void> unregisterDevice({
    required String deviceId,
  });
}

class NotificationRemoteDataSourceImpl
    implements NotificationRemoteDataSource {
  final Dio dio;

  NotificationRemoteDataSourceImpl(this.dio);

  @override
  Future<void> registerDevice({
    required String token,
    required String deviceId,
    required String platform,
  }) async {
    await dio.post(
      '${DioClient.baseUrl}/api/v1/notifications/devices',
      data: {
        'token': token,
        'platform': platform,
        'deviceId': deviceId,
      },
    );
  }

  @override
  Future<void> unregisterDevice({
    required String deviceId,
  }) async {
    await dio.delete(
      '${DioClient.baseUrl}/api/v1/notifications/devices/$deviceId',
    );
  }
}
