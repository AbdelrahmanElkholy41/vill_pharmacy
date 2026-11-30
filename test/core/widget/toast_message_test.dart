import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/widget/toast_message.dart';

void main() {
  group('AppToast.getErrorMessage', () {
    test('returns a friendly Arabic message for connection errors', () {
      final error = DioException(
        requestOptions: RequestOptions(path: '/pharmacies/nearby'),
        type: DioExceptionType.connectionError,
      );

      expect(
        AppToast.getErrorMessage(error),
        'لا يوجد اتصال بالإنترنت. تحقق من اتصالك وحاول مرة أخرى.',
      );
    });

    test('does not expose raw Dio exception text from a state message', () {
      final message = AppToast.getErrorMessage(
        'DioException [connection error]: SocketException: Failed host lookup',
      );

      expect(message, contains('الإنترنت'));
      expect(message, isNot(contains('DioException')));
      expect(message, isNot(contains('SocketException')));
    });

    test('keeps an existing Arabic business message', () {
      expect(
        AppToast.getErrorMessage('تعذر تحميل الصيدليات القريبة منك. حاول مرة أخرى.'),
        'تعذر تحميل الصيدليات القريبة منك. حاول مرة أخرى.',
      );
    });

    test('does not expose English exception messages', () {
      expect(
        AppToast.getErrorMessage(Exception('Unexpected server failure')),
        'حدث خطأ غير متوقع. حاول مرة أخرى.',
      );
    });

    test('maps unauthorized technical strings to a user message', () {
      expect(
        AppToast.getErrorMessage('Request failed with status code 401'),
        'انتهت صلاحية تسجيل الدخول. سجّل الدخول مرة أخرى.',
      );
    });
  });
}
