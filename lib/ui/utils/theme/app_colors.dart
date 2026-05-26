import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ─── Brand / Primary ────────────────────────────────────────────────────────
  static const Color primary        = Color(0xFFD4AF37); // Gold accent
  static const Color primaryDark    = Color(0xFFAA8C2C);
  static const Color primaryLight   = Color(0xFFE8CC6B);

  // ─── Backgrounds ─────────────────────────────────────────────────────────────
  static const Color bgDark         = Color(0xFF050505);
  static const Color bgSurface      = Color(0xFF0A0A0B);
  static const Color bgCard         = Color(0xFF111113);
  static const Color bgElevated     = Color(0xFF1A1A1C);

  // ─── Neutrals ────────────────────────────────────────────────────────────────
  static const Color white          = Color(0xFFFFFFFF);
  static const Color black          = Color(0xFF000000);
  static const Color transparent    = Color(0x00000000);

  // ─── Grey Scale ──────────────────────────────────────────────────────────────
  static const Color grey100        = Color(0xFFF5F5F5);
  static const Color grey200        = Color(0xFFEEEEEE);
  static const Color grey300        = Color(0xFFE0E0E0);
  static const Color grey400        = Color(0xFFBDBDBD);
  static const Color grey500        = Color(0xFF9E9E9E);
  static const Color grey600        = Color(0xFF757575);
  static const Color grey700        = Color(0xFF616161);
  static const Color grey800        = Color(0xFF424242);
  static const Color grey900        = Color(0xFF212121);

  // ─── Semantic Colors ──────────────────────────────────────────────────────────
  static const Color success        = Color(0xFF43A047);
  static const Color successLight   = Color(0xFFC7E8A1);
  static const Color error          = Color(0xFFD9251C);
  static const Color errorLight     = Color(0xFFFFCDD2);
  static const Color warning        = Color(0xFFFA991C);
  static const Color warningLight   = Color(0xFFFCF2DE);
  static const Color info           = Color(0xFF4499CE);
  static const Color infoLight      = Color(0xFFE5ECF6);

  // ─── Text Colors ──────────────────────────────────────────────────────────────
  static const Color textPrimary    = Color(0xFFFFFFFF);
  static const Color textSecondary  = Color(0xFFB0B0B0);
  static const Color textDisabled   = Color(0xFF6B6B6B);
  static const Color textHint       = Color(0xFF5A5A5A);

  // ─── Border / Divider ─────────────────────────────────────────────────────────
  static const Color border         = Color(0xFF2A2A2C);
  static const Color borderLight    = Color(0xFF1F1F21);
  static const Color divider        = Color(0xFF252527);

  // ─── Shimmer ─────────────────────────────────────────────────────────────────
  static const Color shimmerBase    = Color(0xFF1E1E20);
  static const Color shimmerHigh    = Color(0xFF2A2A2D);

  // ─── Material Swatch ──────────────────────────────────────────────────────────
  static MaterialColor materialPrimary = const MaterialColor(0xFFD4AF37, {
    50:  Color(0xFFFDF8E1),
    100: Color(0xFFFAEDB4),
    200: Color(0xFFF7E082),
    300: Color(0xFFF4D44F),
    400: Color(0xFFEFCA29),
    500: Color(0xFFD4AF37),
    600: Color(0xFFCCAB2C),
    700: Color(0xFFC09D25),
    800: Color(0xFFB5901D),
    900: Color(0xFFA07811),
  });
}
