import 'package:flutter/material.dart';

/// ألوان التطبيق — مصدر واحد للحقيقة.
/// الأسماء القديمة محفوظة عشان باقي الكود يفضل شغال.
class AppColors {
  AppColors._();

  // ── Brand ──────────────────────────────────────────────
  static const Color primary = Color(0xFF0B5D45);
  static const Color primaryDark = Color(0xFF08402F);
  static const Color primaryLight = Color(0xFFDDF0E7); // mint
  static const Color primaryBg = Color(0xFFF1F8F4);

  // ── Surfaces ───────────────────────────────────────────
  static const Color background = Color(0xFFF6F8F7);
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFE3E9E5);

  // ── Text (كلها 4.5:1 كونتراست أو أكتر على الأبيض) ─────────
  static const Color textPrimary = Color(0xFF14201B);
  static const Color textSecondary = Color(0xFF55625C);
  static const Color textMuted = Color(0xFF6B7873);

  // ── Feedback ───────────────────────────────────────────
  static const Color danger = Color(0xFFC62828);
  static const Color dangerBg = Color(0xFFFDECEC);
  static const Color success = Color(0xFF1B7F4B);
  static const Color successBg = Color(0xFFE6F5EC);
  static const Color info = Color(0xFF1565C0);
  static const Color infoBg = Color(0xFFE8F1FB);
  static const Color warning = Color(0xFF9A5B00);
  static const Color warningBg = Color(0xFFFFF3DC);

  static const Color white = Colors.white;

  // ── أسماء قديمة (Legacy) ────────────────────────────────
  static const Color primaryGreen = success;
  static const Color lightGreenBg = successBg;
  static const Color scaffoldBg = background;
  static const Color cardBg = surface;
  static const Color textDark = textPrimary;
  static const Color textGrey = textMuted;
  static const Color gold = Color(0xFFE0A21F);
  static const Color orange = Color(0xFFD9731A);
  static const Color red = danger;
  static const Color borderGrey = border;
}

/// أبعاد ثابتة (شبكة 8).
class AppSpacing {
  AppSpacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  static const double radiusCard = 16;
  static const double radiusControl = 12;
  static const double radiusPill = 100;
  static const double minTouch = 48;
}
