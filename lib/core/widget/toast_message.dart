import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../theme/app_colors.dart';

enum ToastType { success, error, warning }

class AppToast {
  static void show(
    BuildContext context, {
    required String message,
    ToastType type = ToastType.success,
    Duration duration = const Duration(seconds: 3),
  }) {
    final messenger = ScaffoldMessenger.of(context);

    final Color backgroundColor;
    final Color accentColor;
    final IconData icon;

    switch (type) {
      case ToastType.success:
        backgroundColor = AppColors.successBg;
        accentColor = AppColors.success;
        icon = Iconsax.tick_circle;
        break;
      case ToastType.error:
        backgroundColor = AppColors.dangerBg;
        accentColor = AppColors.danger;
        icon = Iconsax.warning_2;
        break;
      case ToastType.warning:
        backgroundColor = AppColors.warningBg;
        accentColor = AppColors.warning;
        icon = Iconsax.info_circle;
        break;
    }

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(icon, color: accentColor, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: backgroundColor,
          behavior: SnackBarBehavior.floating,
          duration: duration,
          dismissDirection: DismissDirection.horizontal,
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
      );
  }

  static void showError(BuildContext context, Object error) {
    show(
      context,
      message: getErrorMessage(error),
      type: ToastType.error,
      duration: const Duration(seconds: 4),
    );
  }

  /// Converts technical/network errors into short, user-friendly Arabic text.
  /// Raw Dio details and server implementation messages must never be shown.
  static String getErrorMessage(
    Object error, {
    String fallback = 'حدث خطأ غير متوقع. حاول مرة أخرى.',

    /// رسالة بديلة لـ 401. في تسجيل الدخول معناها "بيانات غلط" مش "الجلسة انتهت".
    String? unauthorized,
  }) {
    if (error is DioException) {
      final statusCode = error.response?.statusCode;
      final serverMessage = _arabicServerMessage(error.response?.data);

      // Preserve a useful Arabic message returned by the backend only.
      if (serverMessage != null) return serverMessage;

      switch (statusCode) {
        case 400:
          return 'البيانات المدخلة غير صحيحة. راجع البيانات وحاول مرة أخرى.';
        case 401:
          return unauthorized ??
              'انتهت صلاحية تسجيل الدخول. سجّل الدخول مرة أخرى.';
        case 403:
          return 'ليس لديك صلاحية لتنفيذ هذا الإجراء.';
        case 404:
          return 'المعلومات المطلوبة غير موجودة حاليًا.';
        case 408:
          return 'استغرق الاتصال وقتًا أطول من المعتاد. حاول مرة أخرى.';
        case 413:
          return 'حجم الملف كبير جدًا. جرّب صورة أصغر.';
        case 409:
          return 'لا يمكن إتمام الطلب لأن البيانات مسجلة بالفعل أو يوجد تعارض.';
        case 422:
          return 'بعض البيانات غير مكتملة أو غير صحيحة. راجعها وحاول مرة أخرى.';
        case 429:
          return 'تم تنفيذ محاولات كثيرة في وقت قصير. انتظر قليلًا ثم حاول مرة أخرى.';
        case 500:
        case 502:
        case 503:
        case 504:
          return 'الخدمة غير متاحة حاليًا. حاول مرة أخرى بعد قليل.';
      }
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return 'استغرق الاتصال وقتًا أطول من المعتاد. حاول مرة أخرى.';
        case DioExceptionType.connectionError:
          return 'لا يوجد اتصال بالإنترنت. تحقق من اتصالك وحاول مرة أخرى.';
        case DioExceptionType.badCertificate:
          return 'تعذر إنشاء اتصال آمن. حاول مرة أخرى لاحقًا.';
        case DioExceptionType.cancel:
          return 'تم إلغاء الطلب.';
        case DioExceptionType.badResponse:
          return fallback;
        case DioExceptionType.unknown:
          return 'تعذر الاتصال بالخدمة حاليًا. تحقق من الإنترنت وحاول مرة أخرى.';
        case DioExceptionType.transformTimeout:
          return 'استغرق الاتصال وقتًا أطول من المعتاد. حاول مرة أخرى.';
      }
    }

    // State objects sometimes carry an already formatted String rather than
    // the original exception. Never expose technical strings to the UI.
    final message = error is String
        ? error.trim()
        : error is Exception
        ? error.toString().replaceFirst('Exception: ', '').trim()
        : '';

    if (message.isNotEmpty) {
      // Preserve Arabic business messages produced by the application.
      if (RegExp(r'[\u0600-\u06FF]').hasMatch(message)) {
        return message;
      }

      // Handle common technical text defensively if it reaches presentation.
      final normalized = message.toLowerCase();
      if (normalized.contains('socketexception') ||
          normalized.contains('failed host lookup') ||
          normalized.contains('network is unreachable')) {
        return 'لا يوجد اتصال بالإنترنت. تحقق من اتصالك وحاول مرة أخرى.';
      }
      if (normalized.contains('timeoutexception') ||
          normalized.contains('timed out')) {
        return 'استغرق الاتصال وقتًا أطول من المعتاد. حاول مرة أخرى.';
      }
      if (normalized.contains('401') || normalized.contains('unauthorized')) {
        return 'انتهت صلاحية تسجيل الدخول. سجّل الدخول مرة أخرى.';
      }
      if (normalized.contains('dioexception') ||
          normalized.contains('exception') ||
          normalized.contains('null')) {
        return fallback;
      }
    }

    return fallback;
  }

  static String? _arabicServerMessage(dynamic data) {
    if (data is! Map) return null;
    final message = data['message'];

    if (message is String &&
        message.trim().isNotEmpty &&
        RegExp(r'[\u0600-\u06FF]').hasMatch(message)) {
      return message.trim();
    }

    if (message is List) {
      final arabicMessages = message
          .whereType<String>()
          .where((item) => RegExp(r'[\u0600-\u06FF]').hasMatch(item))
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList();
      if (arabicMessages.isNotEmpty) return arabicMessages.join('\n');
    }

    return null;
  }

  static void showSuccess(BuildContext context, String message) {
    show(context, message: message, type: ToastType.success);
  }

  static void showWarning(BuildContext context, String message) {
    show(context, message: message, type: ToastType.warning);
  }
}
