/// إعدادات التشغيل. القيم بتتغيّر وقت البناء من غير تعديل الكود:
///
///   flutter run  --dart-define=API_BASE_URL=https://staging.example.com
///   flutter build apk --release --dart-define=API_BASE_URL=https://api.example.com
class AppConfig {
  AppConfig._();

  /// عنوان الـ API.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://pharmacy-eight-sable.vercel.app',
  );

  /// نطاق "الصيدليات القريبة" بالمتر (الافتراضي 10 كم).
  static const int nearbyRadiusMeters = int.fromEnvironment(
    'NEARBY_RADIUS_METERS',
    defaultValue: 10000,
  );

  /// كل قد إيه نحدّث قايمة الطلبات تلقائيًا.
  static const Duration inboxPollInterval = Duration(seconds: 5);
  static const Duration customerPollInterval = Duration(seconds: 10);
}
