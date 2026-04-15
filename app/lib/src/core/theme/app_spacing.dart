import 'package:flutter/material.dart';

/// Consistent spacing / sizing tokens for Margalia.
abstract final class AppSpacing {
  // ── Base unit: 4px ─────────────────────────────────────────────
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 48;

  // ── Screen-level padding ───────────────────────────────────────
  static const screenH = 24.0;
  static const screenV = 24.0;
  static const screenPadding = EdgeInsets.symmetric(
    horizontal: screenH,
    vertical: screenV,
  );

  // ── Card padding ──────────────────────────────────────────────
  static const cardPadding = EdgeInsets.all(24);
  static const cardPaddingCompact = EdgeInsets.all(16);

  // ── Border radii ──────────────────────────────────────────────
  static const double radiusSm = 12;
  static const double radiusMd = 18;
  static const double radiusLg = 28;
  static const double radiusXl = 32;
  static const double radiusPill = 999;
}
