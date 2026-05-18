import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography system using Inter font from Google Fonts.
class AppTypography {
  AppTypography._();

  static TextStyle get _base => GoogleFonts.inter();

  // ── Display ──
  static TextStyle displayLarge = _base.copyWith(fontSize: 36, fontWeight: FontWeight.w700, letterSpacing: -1.0);
  static TextStyle displayMedium = _base.copyWith(fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -0.5);
  static TextStyle displaySmall = _base.copyWith(fontSize: 24, fontWeight: FontWeight.w600);

  // ── Headline ──
  static TextStyle headlineLarge = _base.copyWith(fontSize: 22, fontWeight: FontWeight.w600);
  static TextStyle headlineMedium = _base.copyWith(fontSize: 18, fontWeight: FontWeight.w600);
  static TextStyle headlineSmall = _base.copyWith(fontSize: 16, fontWeight: FontWeight.w600);

  // ── Body ──
  static TextStyle bodyLarge = _base.copyWith(fontSize: 16, fontWeight: FontWeight.w400);
  static TextStyle bodyMedium = _base.copyWith(fontSize: 14, fontWeight: FontWeight.w400);
  static TextStyle bodySmall = _base.copyWith(fontSize: 12, fontWeight: FontWeight.w400);

  // ── Label ──
  static TextStyle labelLarge = _base.copyWith(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.5);
  static TextStyle labelMedium = _base.copyWith(fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: 0.5);
  static TextStyle labelSmall = _base.copyWith(fontSize: 10, fontWeight: FontWeight.w500, letterSpacing: 0.5);

  // ── Specialized ──
  static TextStyle statValue = _base.copyWith(fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -0.5);
  static TextStyle statLabel = _base.copyWith(fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 1.0);
  static TextStyle taskTitle = _base.copyWith(fontSize: 15, fontWeight: FontWeight.w500);
  static TextStyle taskSubtitle = _base.copyWith(fontSize: 13, fontWeight: FontWeight.w400);
}
