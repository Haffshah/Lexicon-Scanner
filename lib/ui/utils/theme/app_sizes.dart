import 'package:flutter/material.dart';

/// All dimension / spacing / radius / icon-size constants live here.
/// Use these instead of hard-coded numbers anywhere in the UI layer.
class AppSizes {
  AppSizes._();

  // ─── Spacing ──────────────────────────────────────────────────────────────────
  static const double s0   = 0;
  static const double s2   = 2;
  static const double s4   = 4;
  static const double s6   = 6;
  static const double s8   = 8;
  static const double s10  = 10;
  static const double s12  = 12;
  static const double s14  = 14;
  static const double s16  = 16;
  static const double s18  = 18;
  static const double s20  = 20;
  static const double s24  = 24;
  static const double s28  = 28;
  static const double s32  = 32;
  static const double s36  = 36;
  static const double s40  = 40;
  static const double s48  = 48;
  static const double s56  = 56;
  static const double s64  = 64;
  static const double s72  = 72;
  static const double s80  = 80;
  static const double s96  = 96;
  static const double s120 = 120;

  // ─── Border Radius ────────────────────────────────────────────────────────────
  static const double radiusXS  = 4;
  static const double radiusSM  = 8;
  static const double radiusMD  = 12;
  static const double radiusLG  = 16;
  static const double radiusXL  = 20;
  static const double radiusXXL = 24;
  static const double radiusFull = 999;

  // ─── Icon Sizes ───────────────────────────────────────────────────────────────
  static const double iconXS = 14;
  static const double iconSM = 18;
  static const double iconMD = 22;
  static const double iconLG = 28;
  static const double iconXL = 36;

  // ─── Font Sizes ───────────────────────────────────────────────────────────────
  static const double fontXS    = 10;
  static const double fontSM    = 12;
  static const double fontBase  = 14;
  static const double fontMD    = 16;
  static const double fontLG    = 18;
  static const double fontXL    = 20;
  static const double fontXXL   = 24;
  static const double fontH3    = 28;
  static const double fontH2    = 32;
  static const double fontH1    = 40;

  // ─── Button / Widget Dimensions ───────────────────────────────────────────────
  static const double buttonHeight     = 52;
  static const double buttonHeightSM   = 40;
  static const double buttonHeightLG   = 60;
  static const double appBarHeight     = 56;
  static const double bottomNavHeight  = 72;
  static const double drawerWidth      = 280;
  static const double cardElevation   = 4;

  // ─── Card Scanner Specific ────────────────────────────────────────────────────
  static const double scanFrameWidth   = 300;
  static const double scanFrameHeight  = 180;
  static const double fabSize          = 64;

  // ─── Padding Shortcuts ────────────────────────────────────────────────────────
  static const EdgeInsets paddingPage   = EdgeInsets.all(s20);
  static const EdgeInsets paddingCard   = EdgeInsets.all(s16);
  static const EdgeInsets paddingInline = EdgeInsets.symmetric(horizontal: s16, vertical: s12);
}
