/// دوال تنسيق للعرض فقط — مفيش لوجيك بيزنس هنا.
class Fmt {
  Fmt._();

  static const _arDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

  /// يحوّل 0-9 لأرقام عربية: 652 → ٦٥٢
  static String digits(Object value) {
    final s = value.toString();
    final b = StringBuffer();
    for (final ch in s.runes) {
      final c = String.fromCharCode(ch);
      final i = int.tryParse(c);
      b.write(i != null ? _arDigits[i] : c);
    }
    return b.toString();
  }

  /// السعر: 652.0 → "٦٥٢ ج" ، 12.5 → "١٢٫٥ ج"
  static String price(double? value, {String currency = 'ج'}) {
    if (value == null) return '—';
    final isWhole = value == value.roundToDouble();
    final text = isWhole
        ? value.toInt().toString()
        : value.toStringAsFixed(2).replaceFirst('.', '٫');
    return '${digits(text)} $currency';
  }

  /// رقم الطلب بشكل ثابت: "#٢٧٤٥٣" (بيشيل أي # زيادة جاية من الباك).
  static String orderNo(String raw) {
    final clean = raw.replaceAll('#', '').trim();
    return '#${digits(clean)}';
  }

  /// "دلوقتي" / "من ٣ دقايق" / "من ساعتين" / "امبارح ١١:١٦ م" / "٢ ديسمبر"
  static String relative(DateTime dt, {DateTime? now}) {
    final local = dt.toLocal();
    final n = (now ?? DateTime.now());
    final diff = n.difference(local);

    if (diff.inSeconds < 45) return 'دلوقتي';
    if (diff.inMinutes < 60) {
      final m = diff.inMinutes;
      if (m == 1) return 'من دقيقة';
      if (m == 2) return 'من دقيقتين';
      return 'من ${digits(m)} ${m <= 10 ? 'دقايق' : 'دقيقة'}';
    }
    final sameDay =
        local.year == n.year && local.month == n.month && local.day == n.day;
    if (sameDay) {
      final h = diff.inHours;
      if (h == 1) return 'من ساعة';
      if (h == 2) return 'من ساعتين';
      return 'من ${digits(h)} ${h <= 10 ? 'ساعات' : 'ساعة'}';
    }
    final yesterday = n.subtract(const Duration(days: 1));
    final isYesterday =
        local.year == yesterday.year &&
        local.month == yesterday.month &&
        local.day == yesterday.day;
    if (isYesterday) return 'امبارح ${time(local)}';
    return '${digits(local.day)} ${_months[local.month - 1]}';
  }

  /// "١١:١٦ م"
  static String time(DateTime dt) {
    final local = dt.toLocal();
    final h12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final mm = local.minute.toString().padLeft(2, '0');
    return '${digits(h12)}:${digits(mm)} ${local.hour >= 12 ? 'م' : 'ص'}';
  }

  /// "٢ ديسمبر · ١١:١٦ م"
  static String dateTime(DateTime dt) {
    final local = dt.toLocal();
    return '${digits(local.day)} ${_months[local.month - 1]} · ${time(local)}';
  }

  /// "٣٠ دقيقة" / "ساعة" / "ساعة ونص"
  static String minutes(int m) {
    if (m < 60) return '${digits(m)} دقيقة';
    if (m == 60) return 'ساعة';
    if (m == 90) return 'ساعة ونص';
    if (m == 120) return 'ساعتين';
    if (m % 60 == 0) return '${digits(m ~/ 60)} ساعات';
    return '${digits(m)} دقيقة';
  }

  static const _months = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];
}
