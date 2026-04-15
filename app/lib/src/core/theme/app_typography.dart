import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Margalia type scale.
///
/// Display / headline → Cormorant Garamond (literary, serif warmth).
/// Body / label       → Manrope (clean geometric sans for readability).
abstract final class AppTypography {
  // ── Font families ──────────────────────────────────────────────

  static String get displayFamily =>
      GoogleFonts.cormorantGaramond().fontFamily!;
  static String get bodyFamily => GoogleFonts.manrope().fontFamily!;

  // ── Full text theme (used by ThemeData) ────────────────────────

  static TextTheme textTheme() {
    final body = GoogleFonts.manropeTextTheme().apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    );
    final display = GoogleFonts.cormorantGaramondTextTheme(body);

    return display.copyWith(
      // Body keeps Manrope
      bodyLarge: body.bodyLarge,
      bodyMedium: body.bodyMedium,
      bodySmall: body.bodySmall,
      // Labels keep Manrope, bolder
      labelLarge: body.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      labelMedium: body.labelMedium?.copyWith(fontWeight: FontWeight.w600),
      labelSmall: body.labelSmall?.copyWith(fontWeight: FontWeight.w600),
      // Titles in Manrope for UI clarity
      titleLarge: body.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      titleMedium: body.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      titleSmall: body.titleSmall?.copyWith(fontWeight: FontWeight.w600),
    );
  }

  // ── One-off styles ─────────────────────────────────────────────

  /// Large serif heading used for app name / book titles.
  static TextStyle get brandMark => GoogleFonts.cormorantGaramond(
    fontSize: 44,
    fontWeight: FontWeight.w700,
    color: AppColors.deepSea,
    height: 1.1,
  );

  /// Subtitle beneath brand mark on onboarding / login.
  static TextStyle get tagline => GoogleFonts.manrope(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.ink.withValues(alpha: 0.78),
    height: 1.45,
  );

  /// Small caption for signal pills, metadata, timestamps.
  static TextStyle get caption => GoogleFonts.manrope(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.ink.withValues(alpha: 0.55),
    letterSpacing: 0.3,
  );
}
