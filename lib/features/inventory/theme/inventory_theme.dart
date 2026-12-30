import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Stitch Precision Slate Design System Tokens for Inventory
class InventoryTheme {
  // Canvas & Recessed Surfaces
  static const Color surface = Color(0xFFF8F9FF);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF3F3FA);
  static const Color surfaceContainer = Color(0xFFE5EEFF);
  static const Color surfaceContainerHigh = Color(0xFFE8E7EE);
  static const Color surfaceContainerHighest = Color(0xFFE2E2E9);
  static const Color surfaceVariant = Color(0xFFE2E2E9);
  static const Color surfaceDim = Color(0xFFD9D9E0);
  static const Color surfaceBright = Color(0xFFF9F9FF);

  // Brand & Primary Actions
  static const Color primary = Color(0xFF000000);
  static const Color primarySlate = Color(0xFF0F172A);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color secondary = Color(0xFF0051D5); // Electric cobalt
  static const Color secondaryContainer = Color(0xFF346CEF);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryFixed = Color(0xFFDBE1FF); // Secondary fixed container
  static const Color onSecondaryFixed = Color(0xFF00174B); // Deep cobalt text
  static const Color anodizedCyan = Color(0xFF38BDF8);

  // Semantic Alert States
  static const Color success = Color(0xFF10B981); // Cold-quench emerald
  static const Color successContainer = Color(0xFFF0FDF4);
  static const Color successText = Color(0xFF065F46);

  static const Color warning = Color(0xFFF59E0B); // Forge amber
  static const Color warningContainer = Color(0xFFFFFBEB);
  static const Color warningText = Color(0xFFB45309);

  static const Color error = Color(0xFFDC2626); // Industrial red
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  // Text & Contrast
  static const Color onSurface = Color(0xFF0B1C30); // High-emphasis titles & labels
  static const Color onSurfaceVariant = Color(0xFF45464D); // Secondary metadata & specs
  static const Color outline = Color(0xFF76777D); // Muted helper text
  static const Color outlineVariant = Color(0xFFCFD4DC); // 1px hairline border
  static const Color outlineVariantBorder = Color(0xFFE2E8F0);

  // Shapes & Corner Radii
  static const double roundFour = 4.0; // Stitch ROUND_FOUR for technical badges
  static const double roundEight = 8.0;
  static const double roundTwelve = 12.0; // Card radius

  // Typography - Geist (with Inter as platform fallback)
  static TextStyle headlineLgMobile({Color color = onSurface, FontWeight weight = FontWeight.w700}) =>
      GoogleFonts.geist(
        fontSize: 24,
        fontWeight: weight,
        letterSpacing: -0.01 * 24,
        color: color,
        textStyle: const TextStyle(fontFamilyFallback: ['Inter', 'sans-serif']),
      );

  static TextStyle headlineMd({Color color = onSurface, FontWeight weight = FontWeight.w600}) =>
      GoogleFonts.geist(
        fontSize: 18,
        fontWeight: weight,
        letterSpacing: -0.015 * 18,
        color: color,
        textStyle: const TextStyle(fontFamilyFallback: ['Inter', 'sans-serif']),
      );

  static TextStyle headlineSm({Color color = onSurface, FontWeight weight = FontWeight.w600}) =>
      GoogleFonts.geist(
        fontSize: 15,
        fontWeight: weight,
        letterSpacing: -0.01 * 15,
        color: color,
        textStyle: const TextStyle(fontFamilyFallback: ['Inter', 'sans-serif']),
      );

  static TextStyle bodyLg({Color color = onSurface}) =>
      GoogleFonts.geist(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: color,
        textStyle: const TextStyle(fontFamilyFallback: ['Inter', 'sans-serif']),
      );

  static TextStyle bodyMd({Color color = onSurface}) =>
      GoogleFonts.geist(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: color,
        textStyle: const TextStyle(fontFamilyFallback: ['Inter', 'sans-serif']),
      );

  static TextStyle bodySm({Color color = onSurfaceVariant}) =>
      GoogleFonts.geist(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: color,
        textStyle: const TextStyle(fontFamilyFallback: ['Inter', 'sans-serif']),
      );

  // Monospaced Typography - JetBrains Mono with tabular lining figures
  static TextStyle labelMd({Color color = onSurface, FontWeight weight = FontWeight.w600}) =>
      GoogleFonts.jetBrainsMono(
        fontSize: 12,
        fontWeight: weight,
        letterSpacing: 0.02 * 12,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle labelSm({Color color = onSurfaceVariant, FontWeight weight = FontWeight.w500}) =>
      GoogleFonts.jetBrainsMono(
        fontSize: 11,
        fontWeight: weight,
        letterSpacing: 0.04 * 11,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle monoQuantity({Color color = onSurface}) =>
      GoogleFonts.jetBrainsMono(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  // Card Decoration
  static BoxDecoration cardDecoration({
    bool isLowStock = false,
  }) {
    return BoxDecoration(
      color: surfaceContainerLowest,
      borderRadius: BorderRadius.circular(roundTwelve),
      border: Border.all(
        color: isLowStock ? error.withValues(alpha: 0.35) : outlineVariant,
        width: 1.0,
      ),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0A000000),
          blurRadius: 8,
          offset: Offset(0, 1),
        ),
      ],
    );
  }
}
