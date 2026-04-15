import 'package:flutter/material.dart';

/// Margalia color tokens.
///
/// Design rule: "Calm outside books. Magical inside books."
/// The outside palette is muted, warm, and paper-like.
/// The inside-book palette (constellation, journey) will layer in
/// deeper saturations and luminous accents in later batches.
abstract final class AppColors {
  // ── Core neutrals ──────────────────────────────────────────────
  static const background = Color(0xFFF6F0E6); // warm parchment
  static const surface = Color(0xFFFFFBF4); // card / elevated
  static const surfaceDim = Color(0xFFF0E9DD); // subtle container
  static const ink = Color(0xFF1F3440); // primary text

  // ── Brand palette ──────────────────────────────────────────────
  static const deepSea = Color(0xFF294D59); // primary actions
  static const copper = Color(0xFFC58B58); // accent / warmth
  static const moss = Color(0xFF80998D); // tertiary / calm
  static const blush = Color(0xFFD4A69A); // soft emotional accent

  // ── Semantic ───────────────────────────────────────────────────
  static const error = Color(0xFFB3423A);
  static const success = Color(0xFF4E8A6E);

  // ── Opacity helpers ────────────────────────────────────────────
  static Color inkSoft([double opacity = 0.6]) =>
      ink.withValues(alpha: opacity);
  static Color deepSeaSoft([double opacity = 0.12]) =>
      deepSea.withValues(alpha: opacity);

  // ── Gradients ──────────────────────────────────────────────────

  /// Calm vertical gradient used on outer-shell screens (login, home).
  static const calmGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFF8F4ED), Color(0xFFECE2D3), Color(0xFFE3E8E4)],
  );

  /// Hero banner gradient for the home welcome card.
  static const heroBannerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF264B57), Color(0xFF537772), Color(0xFFC78D58)],
  );

  /// Launch / splash gradient.
  static const launchGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF7F2EA), Color(0xFFF1E8DB), Color(0xFFE7E9E4)],
  );
}
