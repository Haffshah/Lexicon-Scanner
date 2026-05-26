import 'package:contact_scanner/ui/utils/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// All TextStyle presets. Import and use directly — never create ad-hoc styles.
class AppTextStyles {
  AppTextStyles._();

  // ─── Font Weights ─────────────────────────────────────────────────────────────
  static const FontWeight fwLight    = FontWeight.w300;
  static const FontWeight fwRegular  = FontWeight.w400;
  static const FontWeight fwMedium   = FontWeight.w500;
  static const FontWeight fwSemiBold = FontWeight.w600;
  static const FontWeight fwBold     = FontWeight.w700;
  static const FontWeight fwExtraBold= FontWeight.w800;

  // ─── Display / Headings ───────────────────────────────────────────────────────
  static final TextStyle displayLarge = GoogleFonts.outfit(
    fontSize: 40,
    fontWeight: fwExtraBold,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
  );
  
  static final TextStyle displayMedium = GoogleFonts.outfit(
    fontSize: 32,
    fontWeight: fwBold,
    color: AppColors.textPrimary,
  );
  
  static final TextStyle displaySmall = GoogleFonts.outfit(
    fontSize: 28,
    fontWeight: fwBold,
    color: AppColors.textPrimary,
  );

  static final TextStyle headlineLarge = GoogleFonts.outfit(
    fontSize: 24,
    fontWeight: fwSemiBold,
    color: AppColors.textPrimary,
  );
  
  static final TextStyle headlineMedium = GoogleFonts.outfit(
    fontSize: 20,
    fontWeight: fwSemiBold,
    color: AppColors.textPrimary,
  );
  
  static final TextStyle headlineSmall = GoogleFonts.outfit(
    fontSize: 18,
    fontWeight: fwMedium,
    color: AppColors.textPrimary,
  );

  // ─── Body ─────────────────────────────────────────────────────────────────────
  static final TextStyle bodyLarge = GoogleFonts.outfit(
    fontSize: 16,
    fontWeight: fwRegular,
    color: AppColors.textPrimary,
  );
  
  static final TextStyle bodyMedium = GoogleFonts.outfit(
    fontSize: 14,
    fontWeight: fwRegular,
    color: AppColors.textPrimary,
  );
  
  static final TextStyle bodySmall = GoogleFonts.outfit(
    fontSize: 12,
    fontWeight: fwRegular,
    color: AppColors.textSecondary,
  );

  // ─── Label / Caption ──────────────────────────────────────────────────────────
  static final TextStyle labelLarge = GoogleFonts.outfit(
    fontSize: 14,
    fontWeight: fwMedium,
    color: AppColors.textPrimary,
  );
  
  static final TextStyle labelMedium = GoogleFonts.outfit(
    fontSize: 12,
    fontWeight: fwMedium,
    color: AppColors.textSecondary,
  );
  
  static final TextStyle labelSmall = GoogleFonts.outfit(
    fontSize: 10,
    fontWeight: fwMedium,
    color: AppColors.textDisabled,
    letterSpacing: 0.5,
  );

  // ─── Button ───────────────────────────────────────────────────────────────────
  static final TextStyle button = GoogleFonts.outfit(
    fontSize: 15,
    fontWeight: fwSemiBold,
    color: AppColors.black,
    letterSpacing: 0.3,
  );

  static final TextStyle buttonOutlined = GoogleFonts.outfit(
    fontSize: 15,
    fontWeight: fwSemiBold,
    color: AppColors.primary,
  );

  // ─── Overline / Tag ───────────────────────────────────────────────────────────
  static final TextStyle overline = GoogleFonts.outfit(
    fontSize: 10,
    fontWeight: fwMedium,
    color: AppColors.textSecondary,
    letterSpacing: 1.5,
  );
}
