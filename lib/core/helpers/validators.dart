/// دوال تحقق للفورم (بترجع رسالة خطأ بالعربي أو null لو سليم).
class Validators {
  Validators._();

  static const _arDigits = '٠١٢٣٤٥٦٧٨٩';

  /// بيحوّل الأرقام العربية (٠-٩) لأرقام إنجليزية: "٠١٠" → "010".
  static String latinDigits(String input) {
    final b = StringBuffer();
    for (final ch in input.split('')) {
      final i = _arDigits.indexOf(ch);
      b.write(i >= 0 ? '$i' : ch);
    }
    return b.toString();
  }

  static String? required(String? value, [String message = 'مطلوب']) {
    return (value == null || value.trim().isEmpty) ? message : null;
  }

  static String? name(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'من فضلك أدخل الاسم';
    if (v.length < 3) return 'الاسم قصير جدًا';
    return null;
  }

  static String? email(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'من فضلك أدخل البريد الإلكتروني';
    // بسيط ومتسامح: شيء@شيء.شيء (بيقبل - و _ وأرقام في الدومين)
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$').hasMatch(v)) {
      return 'البريد الإلكتروني غير صحيح';
    }
    return null;
  }

  /// موبايل مصري: 010 / 011 / 012 / 015 + 8 أرقام (مع قبول الأرقام العربية).
  static String? egyptianMobile(String? value) {
    final v = latinDigits((value ?? '').trim());
    if (v.isEmpty) return 'من فضلك أدخل رقم الهاتف';
    if (!RegExp(r'^(010|011|012|015)[0-9]{8}$').hasMatch(v)) {
      return 'رقم الهاتف غير صحيح (مثال: 01012345678)';
    }
    return null;
  }

  static String? address(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'من فضلك أدخل عنوان التوصيل';
    if (v.length < 5) return 'اكتب العنوان بتفصيل أكتر (الشارع وأقرب علامة)';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'من فضلك أدخل كلمة المرور';
    if (value.length < 8) return 'كلمة المرور يجب ألا تقل عن 8 أحرف';
    return null;
  }
}
