import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';

class DashboardStyle {
  // Surface Colors
  static const Color canvasBg = AppColors.canvasLight;
  static const Color cardBg = AppColors.surfaceContainerLowest;
  static const Color cardSubsurface = AppColors.surfaceContainerLow;
  static const Color cardOutline = Color(0x33C6C6CD); // 1px subtle hairline border
  static const Color activeOutline = AppColors.anodizedCyan;

  // Accents & States
  static const Color primarySlate = AppColors.stitchPrimary;
  static const Color cobaltAccent = AppColors.stitchSecondary;
  static const Color cyanAccent = AppColors.anodizedCyan;
  static const Color emerald = AppColors.coldQuenchEmerald;
  static const Color amber = AppColors.forgeAmber;
  static const Color rose = AppColors.industrialRose;

  // Card Decoration with subtle 1px hairline border & gentle elevation
  static BoxDecoration cardDecoration({
    Color background = cardBg,
    Color borderColor = cardOutline,
    double radius = 12.0,
    double borderWidth = 1.0,
    List<BoxShadow>? shadows,
  }) {
    return BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor, width: borderWidth),
      boxShadow: shadows ?? const [
        BoxShadow(
          color: Color(0x080F172A),
          blurRadius: 6,
          offset: Offset(0, 2),
        ),
      ],
    );
  }

  // Micro-control decoration (inputs, segmented pills)
  static BoxDecoration microControlDecoration({
    Color background = cardSubsurface,
    Color borderColor = cardOutline,
    double radius = 8.0,
  }) {
    return BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor, width: 1.0),
    );
  }

  // Typography - Inter / Geist Headings & Body
  static TextStyle titleLarge({Color color = AppColors.slate900}) =>
      GoogleFonts.inter(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.015 * 22,
        color: color,
      );

  static TextStyle titleMedium({Color color = AppColors.slate900}) =>
      GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.015 * 18,
        color: color,
      );

  static TextStyle titleSmall({Color color = AppColors.slate900}) =>
      GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.01 * 15,
        color: color,
      );

  static TextStyle bodyMedium({Color color = AppColors.slate800}) =>
      GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: color,
      );

  static TextStyle bodySmall({Color color = AppColors.slate600}) =>
      GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.35,
        color: color,
      );

  static TextStyle labelCaption({Color color = AppColors.slate500}) =>
      GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: color,
      );

  // Typography - JetBrains Mono for Metrics, SKUs, and Telemetry
  static TextStyle monoKpiValue({Color color = AppColors.slate900}) =>
      GoogleFonts.jetBrainsMono(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.02 * 22,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: color,
      );

  static TextStyle monoMetric({Color color = AppColors.slate900, double fontSize = 16}) =>
      GoogleFonts.jetBrainsMono(
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: color,
      );

  static TextStyle monoLabel({Color color = AppColors.slate700, double fontSize = 12}) =>
      GoogleFonts.jetBrainsMono(
        fontSize: fontSize,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.02,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: color,
      );

  static TextStyle monoBadge({Color color = AppColors.slate800, double fontSize = 11}) =>
      GoogleFonts.jetBrainsMono(
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.04,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: color,
      );
}
