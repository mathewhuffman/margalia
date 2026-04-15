import 'package:flutter/material.dart';

/// Color profile for the dark space-themed journey and reflections screens.
///
/// Each profile defines every color used on the constellation path and
/// book-thoughts screens so users can personalise the "inside-book"
/// experience from their reader profile.
class JourneyTheme {
  const JourneyTheme({
    required this.id,
    required this.name,
    required this.tagline,
    required this.backgroundGradient,
    required this.accent,
    required this.secondary,
    required this.cardStart,
    required this.cardEnd,
    required this.cardMid,
    required this.hazeAccent,
    required this.hazeDeep,
    required this.starColors,
    required this.pathActiveStart,
    required this.pathActiveEnd,
    required this.completedNodeStart,
    required this.completedNodeEnd,
    required this.currentNodeStart,
    required this.currentNodeEnd,
    required this.unreadNodeStart,
    required this.unreadNodeEnd,
    required this.composerGradient,
    required this.swatchPrimary,
    required this.swatchSecondary,
    required this.swatchBackground,
  });

  final String id;
  final String name;
  final String tagline;

  /// 4-stop vertical gradient for screen backgrounds.
  final List<Color> backgroundGradient;

  /// Primary accent (buttons, highlights, active states).
  final Color accent;

  /// Secondary accent (tertiary chips, completed states).
  final Color secondary;

  /// Card / panel gradient stops.
  final Color cardStart;
  final Color cardEnd;
  final Color cardMid;

  /// Nebula haze colors for the backdrop painter.
  final Color hazeAccent;
  final Color hazeDeep;

  /// Star dot colors for the backdrop painter.
  final List<Color> starColors;

  /// Constellation active-path gradient.
  final Color pathActiveStart;
  final Color pathActiveEnd;

  /// Node orb gradients per state.
  final Color completedNodeStart;
  final Color completedNodeEnd;
  final Color currentNodeStart;
  final Color currentNodeEnd;
  final Color unreadNodeStart;
  final Color unreadNodeEnd;

  /// Composer bottom-sheet gradient (3 stops).
  final List<Color> composerGradient;

  /// Preview swatches for the profile selector.
  final Color swatchPrimary;
  final Color swatchSecondary;
  final Color swatchBackground;

  /// Dark-mode [InputDecorationTheme] tuned to this profile's accent.
  InputDecorationTheme get inputDecorationTheme => InputDecorationTheme(
        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
        labelStyle: TextStyle(color: accent.withValues(alpha: 0.8)),
        floatingLabelStyle: TextStyle(color: accent),
        enabledBorder: UnderlineInputBorder(
          borderSide:
              BorderSide(color: Colors.white.withValues(alpha: 0.18)),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: accent),
        ),
      );

  // ── Profiles ───────────────────────────────────────────────────

  static const deepCosmos = JourneyTheme(
    id: 'deep_cosmos',
    name: 'Deep Cosmos',
    tagline: 'Copper constellations in a deep teal sky',
    backgroundGradient: [
      Color(0xFF08131B),
      Color(0xFF10212B),
      Color(0xFF18303A),
      Color(0xFF28434C),
    ],
    accent: Color(0xFFC58B58),
    secondary: Color(0xFF80998D),
    cardStart: Color(0xFF17303A),
    cardEnd: Color(0xFF1E3842),
    cardMid: Color(0xFF284954),
    hazeAccent: Color(0xFFC58B58),
    hazeDeep: Color(0xFF294D59),
    starColors: [
      Color(0x30FFFFFF),
      Color(0x28E8B4F8),
      Color(0x2888D4F0),
      Color(0x28F8C882),
      Color(0x24F09898),
      Color(0x2498E8B8),
      Color(0x24C8A8F0),
      Color(0x28F0D868),
    ],
    pathActiveStart: Color(0xFF80998D),
    pathActiveEnd: Color(0xFFC58B58),
    completedNodeStart: Color(0xFF6C8F84),
    completedNodeEnd: Color(0xFF80998D),
    currentNodeStart: Color(0xFFB27C48),
    currentNodeEnd: Color(0xFFC58B58),
    unreadNodeStart: Color(0xFF3D5861),
    unreadNodeEnd: Color(0xFF5A7280),
    composerGradient: [
      Color(0xFF11232D),
      Color(0xFF17303A),
      Color(0xFF1E3842),
    ],
    swatchPrimary: Color(0xFFC58B58),
    swatchSecondary: Color(0xFF80998D),
    swatchBackground: Color(0xFF10212B),
  );

  static const celestialRose = JourneyTheme(
    id: 'celestial_rose',
    name: 'Celestial Rose',
    tagline: 'Rose gold and amethyst under a twilight veil',
    backgroundGradient: [
      Color(0xFF0E0A14),
      Color(0xFF1A1224),
      Color(0xFF2A1C34),
      Color(0xFF3A2842),
    ],
    accent: Color(0xFFD4A0A0),
    secondary: Color(0xFF9B7DB8),
    cardStart: Color(0xFF261A30),
    cardEnd: Color(0xFF321E3A),
    cardMid: Color(0xFF3A2844),
    hazeAccent: Color(0xFFD4A0A0),
    hazeDeep: Color(0xFF6B4D8A),
    starColors: [
      Color(0x30FFFFFF),
      Color(0x2CF8B8D0),
      Color(0x28D098E0),
      Color(0x28F0D0A8),
      Color(0x24E8A8C8),
      Color(0x28B8A0E8),
      Color(0x24F8C8E0),
      Color(0x28E0B8F0),
    ],
    pathActiveStart: Color(0xFF9B7DB8),
    pathActiveEnd: Color(0xFFD4A0A0),
    completedNodeStart: Color(0xFF8A6BA8),
    completedNodeEnd: Color(0xFF9B7DB8),
    currentNodeStart: Color(0xFFC08888),
    currentNodeEnd: Color(0xFFD4A0A0),
    unreadNodeStart: Color(0xFF443454),
    unreadNodeEnd: Color(0xFF5E4870),
    composerGradient: [
      Color(0xFF140E1C),
      Color(0xFF261A30),
      Color(0xFF321E3A),
    ],
    swatchPrimary: Color(0xFFD4A0A0),
    swatchSecondary: Color(0xFF9B7DB8),
    swatchBackground: Color(0xFF1A1224),
  );

  static const mysticEmber = JourneyTheme(
    id: 'mystic_ember',
    name: 'Mystic Ember',
    tagline: 'Firelight and emerald in an ancient library',
    backgroundGradient: [
      Color(0xFF0C0A08),
      Color(0xFF1A1410),
      Color(0xFF2A201A),
      Color(0xFF3A2E24),
    ],
    accent: Color(0xFFD4843A),
    secondary: Color(0xFF6B9E8A),
    cardStart: Color(0xFF261E16),
    cardEnd: Color(0xFF30261E),
    cardMid: Color(0xFF3A2E24),
    hazeAccent: Color(0xFFD4843A),
    hazeDeep: Color(0xFF4A6E5E),
    starColors: [
      Color(0x30FFFFFF),
      Color(0x28F0B868),
      Color(0x24E07848),
      Color(0x2898D8A8),
      Color(0x24D09858),
      Color(0x2878B898),
      Color(0x28F0C878),
      Color(0x24C86848),
    ],
    pathActiveStart: Color(0xFF6B9E8A),
    pathActiveEnd: Color(0xFFD4843A),
    completedNodeStart: Color(0xFF5A8E7A),
    completedNodeEnd: Color(0xFF6B9E8A),
    currentNodeStart: Color(0xFFC07030),
    currentNodeEnd: Color(0xFFD4843A),
    unreadNodeStart: Color(0xFF3A3028),
    unreadNodeEnd: Color(0xFF544840),
    composerGradient: [
      Color(0xFF140E0A),
      Color(0xFF261E16),
      Color(0xFF30261E),
    ],
    swatchPrimary: Color(0xFFD4843A),
    swatchSecondary: Color(0xFF6B9E8A),
    swatchBackground: Color(0xFF1A1410),
  );

  static const enchantedDusk = JourneyTheme(
    id: 'enchanted_dusk',
    name: 'Enchanted Dusk',
    tagline: 'Amber and orchid at the golden hour',
    backgroundGradient: [
      Color(0xFF0A0C14),
      Color(0xFF141824),
      Color(0xFF1E2838),
      Color(0xFF2C3848),
    ],
    accent: Color(0xFFD4A438),
    secondary: Color(0xFFA878B8),
    cardStart: Color(0xFF1C2232),
    cardEnd: Color(0xFF24283A),
    cardMid: Color(0xFF2C3244),
    hazeAccent: Color(0xFFD4A438),
    hazeDeep: Color(0xFF6850A0),
    starColors: [
      Color(0x30FFFFFF),
      Color(0x28F0D070),
      Color(0x28C088D8),
      Color(0x2870B8C8),
      Color(0x24E0B848),
      Color(0x28B898E0),
      Color(0x24F0C060),
      Color(0x2890A8D0),
    ],
    pathActiveStart: Color(0xFFA878B8),
    pathActiveEnd: Color(0xFFD4A438),
    completedNodeStart: Color(0xFF9068A8),
    completedNodeEnd: Color(0xFFA878B8),
    currentNodeStart: Color(0xFFC09030),
    currentNodeEnd: Color(0xFFD4A438),
    unreadNodeStart: Color(0xFF343850),
    unreadNodeEnd: Color(0xFF484E68),
    composerGradient: [
      Color(0xFF0E1018),
      Color(0xFF1C2232),
      Color(0xFF24283A),
    ],
    swatchPrimary: Color(0xFFD4A438),
    swatchSecondary: Color(0xFFA878B8),
    swatchBackground: Color(0xFF141824),
  );

  /// All available profiles.
  static const all = [deepCosmos, celestialRose, mysticEmber, enchantedDusk];

  /// Look up a profile by [id], falling back to [deepCosmos].
  static JourneyTheme byId(String? id) {
    if (id == null) return deepCosmos;
    return all.firstWhere((t) => t.id == id, orElse: () => deepCosmos);
  }
}
