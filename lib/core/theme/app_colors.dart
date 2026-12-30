import 'package:flutter/material.dart';

class AppColors {
  // Brand Colors (Legacy & Generic)
  static const Color primary = Color(0xFF1E3A5F);
  static const Color primaryLight = Color(0xFF2A4F7F);
  static const Color secondary = Color(0xFF4A90D9);
  static const Color accent = Color(0xFFF59E0B);

  // Stitch Precision Slate & Electric Blue Tokens
  static const Color brandPrimary = Color(0xFF0051D5);
  static const Color brandActive = Color(0xFF003EA8);
  static const Color brandContainer = Color(0xFFDBE1FF);
  static const Color brandDark = Color(0xFF0B1C30);
  static const Color stitchPrimary = Color(0xFF0F172A);
  static const Color stitchPrimaryBlack = Color(0xFF000000);
  static const Color stitchSecondary = Color(0xFF0051D5);
  static const Color secondaryContainer = Color(0xFF316BF3);
  static const Color electricCobalt = Color(0xFF0051D5);
  static const Color anodizedCyan = Color(0xFF38BDF8);

  // Precision Slate Surfaces
  static const Color canvasLight = Color(0xFFF8F9FF);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF3F3FA);
  static const Color surfaceContainer = Color(0xFFE5EEFF);
  static const Color surfaceContainerHigh = Color(0xFFE8E7EE);
  static const Color surfaceContainerHighest = Color(0xFFD3E4FE);
  static const Color outlineVariant = Color(0xFFC6C6CD);
  static const Color outline = Color(0xFF76777D);

  // Precision Slate & Billet (Dark Mode Tokens)
  static const Color canvasDark = Color(0xFF0B1326);
  static const Color surfaceContainerLowDark = Color(0xFF131B2E);
  static const Color surfaceContainerDark = Color(0xFF171F33);
  static const Color surfaceContainerHighDark = Color(0xFF222A3D);
  static const Color surfaceContainerHighestDark = Color(0xFF2D3449);
  static const Color surfaceContainerLowestDark = Color(0xFF060E20);

  // Stitch Semantic States
  static const Color coldQuenchEmerald = Color(0xFF10B981);
  static const Color emeraldBg = Color(0xFFECFDF5);
  static const Color emeraldBorder = Color(0xFF6EE7B7);
  static const Color emeraldText = Color(0xFF065F46);

  static const Color forgeAmber = Color(0xFFF59E0B);
  static const Color amberBg = Color(0xFFFFFBEB);
  static const Color amberBorder = Color(0xFFFCD34D);
  static const Color amberText = Color(0xFFB45309);

  static const Color industrialRose = Color(0xFFBA1A1A);
  static const Color roseBg = Color(0xFFFFDAD6);
  static const Color roseBorder = Color(0xFFFCA5A5);
  static const Color roseText = Color(0xFF93000A);

  // Stitch Precision Slate Semantic Tokens
  static const Color primaryContainer = Color(0xFF131B2E);
  static const Color secondaryFixed = Color(0xFFDBE1FF);
  static const Color warning = forgeAmber;
  static const Color error = industrialRose;
  static const Color stitchError = industrialRose;
  static const Color errorContainer = roseBg;
  static const Color onErrorContainer = roseText;
  static const Color stitchWarning = forgeAmber;
  static const Color warningContainer = Color(0xFFFEF3C7);
  static const Color onWarningContainer = Color(0xFFB45309);
  static const Color stitchSuccess = coldQuenchEmerald;
  static const Color successContainer = emeraldBg;
  static const Color onSuccessContainer = emeraldText;
  static const Color onSurface = Color(0xFF0B1C30);
  static const Color onSurfaceVariant = Color(0xFF45464D);
  static const Color inverseSurface = Color(0xFF213145);
  static const Color inverseOnSurface = Color(0xFFF0F0F7);

  // Surfaces & Backgrounds
  static const Color surface = Color(0xFFF8FAFC);
  static const Color surfaceDim = Color(0xFFEEF2F6);
  static const Color white = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE2E8F0);

  // Slate Neutral Scale
  static const Color slate900 = Color(0xFF0F172A);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate600 = Color(0xFF475569);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate200 = Color(0xFFE2E8F0);
  static const Color slate100 = Color(0xFFF1F5F9);
  static const Color slate50 = Color(0xFFF8FAFC);

  // Telemetry & Indicators
  static const Color telemetryGreen = Color(0xFF10B981);

  // Error States
  static const Color errorRed = Color(0xFFDC2626);
  static const Color errorBg = Color(0xFFFEF2F2);
  static const Color errorBorder = Color(0xFFFCA5A5);

  // Stitch Precision Slate Exact Tokens (Section 2.1)
  static const Color canvasBackground = Color(0xFFF8F9FF);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color recessedContainerLow = Color(0xFFEFF4FF);
  static const Color recessedContainer = Color(0xFFE5EEFF);
  static const Color recessedContainerHigh = Color(0xFFDCE9FF);
  static const Color borderNeutral = Color(0xFFE5E7EB);
  static const Color borderFocused = Color(0xFFD1D5DB);
  static const Color actionPrimary = Color(0xFF0F172A);
  static const Color actionPrimaryActive = Color(0xFF1E293B);
  static const Color brandCobalt = Color(0xFF0051D5);
  static const Color brandCobaltLight = Color(0xFF2563EB);
  static const Color cyanHighlight = Color(0xFF38BDF8);

  // Precision Slate Aliases
  static const Color precisionSlateCanvas = canvasBackground;
  static const Color precisionSlateSurface = surfaceCard;
  static const Color precisionSlateBorder = borderNeutral;
  static const Color precisionSlatePrimary = actionPrimary;
  static const Color precisionSlateAccent = brandCobalt;
  static const Color precisionSlateCyan = cyanHighlight;
  static const Color precisionSlateRecessed = recessedContainerLow;
  static const Color precisionSlateTextPrimary = textPrimary;
  static const Color precisionSlateTextSecondary = textSecondary;
  static const Color precisionSlateTextMuted = textTertiary;

  static const Color success = Color(0xFF10B981);
  static const Color danger = Color(0xFFDC2626);

  // Text Hierarchy
  static const Color textPrimary = Color(0xFF0B1C30);
  static const Color textSecondary = Color(0xFF45464D);
  static const Color textTertiary = Color(0xFF76777D);

  // Status Colors (Section 2.2)
  static const Color statusDraftContainer = Color(0xFFF3F4F6);
  static const Color statusDraftLabel = Color(0xFF374151);
  static const Color statusDraftHairline = Color(0xFFE5E7EB);

  static const Color statusPrepContainer = Color(0xFFEFF6FF);
  static const Color statusPrepLabel = Color(0xFF1D4ED8);
  static const Color statusPrepHairline = Color(0xFFBFDBFE);

  static const Color statusReviewContainer = Color(0xFFFEF3C7);
  static const Color statusReviewLabel = Color(0xFFB45309);
  static const Color statusReviewHairline = Color(0xFFFDE68A);

  static const Color statusPaintingContainer = Color(0xFFF5F3FF);
  static const Color statusPaintingLabel = Color(0xFF6D28D9);
  static const Color statusPaintingHairline = Color(0xFFDDD6FE);

  static const Color statusCompletedContainer = Color(0xFFECFDF5);
  static const Color statusCompletedLabel = Color(0xFF065F46);
  static const Color statusCompletedHairline = Color(0xFFA7F3D0);

  static const Color statusCancelledContainer = Color(0xFFFEF2F2);
  static const Color statusCancelledLabel = Color(0xFF991B1B);
  static const Color statusCancelledHairline = Color(0xFFFECACA);

  // Backward compatibility alias definitions
  static const Color versionPillBg = Color(0xFFEFF6FF);
  static const Color versionPillBorder = Color(0xFFBFDBFE);
  static const Color versionPillText = Color(0xFF1D4ED8);
  static const Color text = Color(0xFF0B1C30);
  static const Color textMuted = Color(0xFF76777D);

  static const Color statusDraftBg = statusDraftContainer;
  static const Color statusDraftText = statusDraftLabel;
  static const Color statusDraftBorder = statusDraftHairline;

  static const Color statusPrepBg = statusPrepContainer;
  static const Color statusPrepText = statusPrepLabel;
  static const Color statusPrepBorder = statusPrepHairline;

  static const Color statusReviewBg = statusReviewContainer;
  static const Color statusReviewText = statusReviewLabel;
  static const Color statusReviewBorder = statusReviewHairline;

  static const Color statusPaintingBg = statusPaintingContainer;
  static const Color statusPaintingText = statusPaintingLabel;
  static const Color statusPaintingBorder = statusPaintingHairline;

  static const Color statusCompletedBg = statusCompletedContainer;
  static const Color statusCompletedText = statusCompletedLabel;
  static const Color statusCompletedBorder = statusCompletedHairline;

  static const Color statusCancelledBg = statusCancelledContainer;
  static const Color statusCancelledText = statusCancelledLabel;
  static const Color statusCancelledBorder = statusCancelledHairline;

  static StatusBadgeStyle getStatusStyle(String status) {
    switch (status.toLowerCase()) {
      case 'draft':
        return const StatusBadgeStyle(
          container: statusDraftContainer,
          text: statusDraftLabel,
          border: statusDraftHairline,
          label: 'Draft',
        );
      case 'confirmed':
        return const StatusBadgeStyle(
          container: statusPrepContainer,
          text: statusPrepLabel,
          border: statusPrepHairline,
          label: 'Confirmed',
        );
      case 'in_review':
      case 'in review':
      case 'submitted':
        return const StatusBadgeStyle(
          container: statusReviewContainer,
          text: statusReviewLabel,
          border: statusReviewHairline,
          label: 'In Review',
        );
      case 'received':
        return const StatusBadgeStyle(
          container: statusCompletedContainer,
          text: statusCompletedLabel,
          border: statusCompletedHairline,
          label: 'Received',
        );
      case 'partial':
        return const StatusBadgeStyle(
          container: statusPrepContainer,
          text: statusPrepLabel,
          border: statusPrepHairline,
          label: 'Partial Inbound',
        );
      case 'preparation':
      case 'prep':
      case 'in production':
      case 'production':
        return const StatusBadgeStyle(
          container: statusPrepContainer,
          text: statusPrepLabel,
          border: statusPrepHairline,
          label: 'In Production',
        );
      case 'review':
      case 'qa review':
      case 'qa check':
        return const StatusBadgeStyle(
          container: statusReviewContainer,
          text: statusReviewLabel,
          border: statusReviewHairline,
          label: 'QA Review',
        );
      case 'painting':
      case 'coating':
        return const StatusBadgeStyle(
          container: statusPaintingContainer,
          text: statusPaintingLabel,
          border: statusPaintingHairline,
          label: 'Coating House',
        );
      case 'completed':
      case 'dispatched':
        return const StatusBadgeStyle(
          container: statusCompletedContainer,
          text: statusCompletedLabel,
          border: statusCompletedHairline,
          label: 'Completed',
        );
      case 'cancelled':
        return const StatusBadgeStyle(
          container: statusCancelledContainer,
          text: statusCancelledLabel,
          border: statusCancelledHairline,
          label: 'Cancelled',
        );
      default:
        return const StatusBadgeStyle(
          container: statusDraftContainer,
          text: statusDraftLabel,
          border: statusDraftHairline,
          label: 'Pending',
        );
    }
  }
}

class StatusBadgeStyle {
  final Color container;
  final Color text;
  final Color border;
  final String label;

  const StatusBadgeStyle({
    required this.container,
    required this.text,
    required this.border,
    required this.label,
  });
}

