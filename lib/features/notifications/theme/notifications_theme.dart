import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Stitch Precision Slate Design Tokens for Plant Notifications Hub
class NotificationsTheme {
  // Canvas & Surface Colors
  static const Color canvasBase = Color(0xFFF8F9FF);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFEFF4FF);
  static const Color surfaceContainer = Color(0xFFE5EEFF);
  static const Color surfaceContainerHigh = Color(0xFFE8E7EE);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);

  // Text & Content Hierarchy
  static const Color onSurface = Color(0xFF1A1B20); // High-emphasis Slate-Black
  static const Color onSurfaceVariant = Color(0xFF45464D); // Secondary metadata
  static const Color outline = Color(0xFF76777D); // Muted technical labels
  static const Color outlineVariant = Color(0xFFC6C6CD); // Hairline borders
  static const Color borderHairline = Color(0xFFE5EEFF);

  // Brand & Interactive Accents
  static const Color primary = Color(0xFF000000);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color secondary = Color(0xFF0051D5); // Electric Cobalt
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFF316BF3);
  static const Color secondaryFixedDim = Color(0xFFB4C5FF);

  // Operational Severity & Status Accents
  static const Color criticalError = Color(0xFFBA1A1A);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  static const Color warning = Color(0xFFF59E0B);
  static const Color warningContainer = Color(0xFFFEF3C7);
  static const Color onWarningContainer = Color(0xFFB45309);

  static const Color success = Color(0xFF10B981);
  static const Color successContainer = Color(0xFFECFDF5);
  static const Color onSuccessContainer = Color(0xFF065F46);

  static const Color securitySlate = Color(0xFF76777D);
  static const Color systemDim = Color(0xFFB4C5FF);

  // Card Decoration
  static BoxDecoration cardDecoration({
    Color background = surfaceCard,
    Color borderColor = borderHairline,
    double radius = 8.0,
    bool isRead = false,
  }) {
    return BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor, width: 1.0),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0A000000),
          blurRadius: 4,
          offset: Offset(0, 1),
        ),
      ],
    );
  }

  // Micro-control Radius
  static const double radiusMicro = 4.0;
  static const double radiusCard = 8.0;
  static const double radiusPill = 9999.0;

  // Typography - Dual Font Scale: Geist & JetBrains Mono
  static TextStyle displayLgMobile({Color color = onSurface}) =>
      GoogleFonts.geist(
        fontSize: 28,
        height: 36 / 28,
        letterSpacing: -0.015 * 28,
        fontWeight: FontWeight.w600,
        color: color,
        textStyle: const TextStyle(fontFamilyFallback: ['Inter', 'sans-serif']),
      );

  static TextStyle headlineLgMobile({Color color = onSurface}) =>
      GoogleFonts.geist(
        fontSize: 24,
        height: 32 / 24,
        letterSpacing: -0.01 * 24,
        fontWeight: FontWeight.w600,
        color: color,
        textStyle: const TextStyle(fontFamilyFallback: ['Inter', 'sans-serif']),
      );

  static TextStyle headlineSm({Color color = onSurface}) =>
      GoogleFonts.geist(
        fontSize: 16,
        height: 24 / 16,
        letterSpacing: -0.01 * 16,
        fontWeight: FontWeight.w600,
        color: color,
        textStyle: const TextStyle(fontFamilyFallback: ['Inter', 'sans-serif']),
      );

  static TextStyle bodyMd({Color color = onSurface}) =>
      GoogleFonts.geist(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w400,
        color: color,
        textStyle: const TextStyle(fontFamilyFallback: ['Inter', 'sans-serif']),
      );

  static TextStyle bodySm({Color color = onSurfaceVariant}) =>
      GoogleFonts.geist(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w400,
        color: color,
        textStyle: const TextStyle(fontFamilyFallback: ['Inter', 'sans-serif']),
      );

  static TextStyle labelMd({Color color = onSurface}) =>
      GoogleFonts.jetBrainsMono(
        fontSize: 12,
        height: 16 / 12,
        letterSpacing: 0.02 * 12,
        fontWeight: FontWeight.w500,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle labelSm({
    Color color = onSurfaceVariant,
    FontWeight weight = FontWeight.w500,
    bool uppercase = false,
  }) =>
      GoogleFonts.jetBrainsMono(
        fontSize: 11,
        height: 14 / 11,
        letterSpacing: 0.04 * 11,
        fontWeight: weight,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
