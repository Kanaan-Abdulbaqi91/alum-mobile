import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTypography {
  // Primary Interface Typography (Inter / Geist)
  static TextStyle get displayLg => GoogleFonts.inter(
        fontSize: 28,
        height: 36 / 28,
        letterSpacing: -0.015,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      );

  static TextStyle get displayLgMobile => displayLg;
  static TextStyle get headlineLgMobile => headlineLg;

  static TextStyle get headlineLg => GoogleFonts.inter(
        fontSize: 24,
        height: 32 / 24,
        letterSpacing: -0.01,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      );

  static TextStyle get headlineMd => GoogleFonts.inter(
        fontSize: 20,
        height: 28 / 20,
        letterSpacing: -0.015,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      );

  static TextStyle get headlineSm => GoogleFonts.inter(
        fontSize: 16,
        height: 24 / 16,
        letterSpacing: -0.01,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      );

  static TextStyle get bodyLg => GoogleFonts.inter(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w400,
        color: AppColors.textPrimary,
      );

  static TextStyle get bodyMd => GoogleFonts.inter(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
      );

  static TextStyle get bodySm => GoogleFonts.inter(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w400,
        color: AppColors.textMuted,
      );

  // Technical Readouts & Tabular Numbers (JetBrains Mono with Tabular Numerals)
  static TextStyle get labelMd => GoogleFonts.jetBrainsMono(
        fontSize: 12,
        height: 16 / 12,
        letterSpacing: 0.02,
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimary,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle get labelSm => GoogleFonts.jetBrainsMono(
        fontSize: 11,
        height: 14 / 11,
        letterSpacing: 0.04,
        fontWeight: FontWeight.w500,
        color: AppColors.textMuted,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle get monoDisplay => GoogleFonts.jetBrainsMono(
        fontSize: 24,
        height: 30 / 24,
        letterSpacing: -0.02,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  // Convenience aliases for screens
  static TextStyle get tabular => labelMd;
  static TextStyle get titleMedium => headlineSm;
  static TextStyle get h3Bold => headlineMd;
  static TextStyle get bodySmall => bodySm;
  static TextStyle get captionMuted => bodySm;
  static TextStyle get buttonPrimary => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      );
  static String? get monoFontFamily => GoogleFonts.jetBrainsMono().fontFamily;
}
