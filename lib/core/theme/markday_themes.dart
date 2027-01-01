import 'package:material_ui/material_ui.dart';

class MarkDayThemePalette {
  const MarkDayThemePalette({
    required this.id,
    required this.name,
    required this.gradientColors,
    required this.glassTint,
    required this.glassBorder,
    required this.accent,
    required this.primaryText,
    required this.secondaryText,
    required this.defaultParticleStyle,
    required this.particleColor,
    this.secondaryAccent,
  });

  final String id;
  final String name;
  final List<Color> gradientColors;
  final Color glassTint;
  final Color glassBorder;
  final Color accent;
  final Color? secondaryAccent;
  final Color primaryText;
  final Color secondaryText;
  final String defaultParticleStyle;
  final Color particleColor;

  List<String> get gradientHex => gradientColors
      .map((c) => '#${c.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}')
      .toList();
}

const List<MarkDayThemePalette> kMarkDayThemes = [
  MarkDayThemePalette(
    id: 'friendsgiving_glow',
    name: 'Friendsgiving Glow',
    gradientColors: [
      Color(0xFF3B1228),
      Color(0xFF9E2B3D),
      Color(0xFFE86F3A),
      Color(0xFFF4B860),
    ],
    glassTint: Color(0x29FFFFFF),
    glassBorder: Color(0x59FFE8CC),
    accent: Color(0xFFFFB74D),
    primaryText: Color(0xFFFFF9F2),
    secondaryText: Color(0xFFF6DEC8),
    defaultParticleStyle: 'embers',
    particleColor: Color(0xFFFFD180),
  ),
  MarkDayThemePalette(
    id: 'sunset_berry_pop',
    name: 'Sunset Berry Pop',
    gradientColors: [
      Color(0xFF1F0B3B),
      Color(0xFF7C1D6F),
      Color(0xFFE34F6F),
      Color(0xFFFF9A62),
    ],
    glassTint: Color(0x26FFFFFF),
    glassBorder: Color(0x52FFD1DC),
    accent: Color(0xFFFF7597),
    primaryText: Color(0xFFFFFFFF),
    secondaryText: Color(0xFFFFDDE7),
    defaultParticleStyle: 'sparkles',
    particleColor: Color(0xFFFFC1D3),
  ),
  MarkDayThemePalette(
    id: 'aurora_emerald',
    name: 'Aurora Emerald',
    gradientColors: [
      Color(0xFF071A23),
      Color(0xFF0E4D52),
      Color(0xFF189A8A),
      Color(0xFF7BE495),
    ],
    glassTint: Color(0x21FFFFFF),
    glassBorder: Color(0x4DB8F2E6),
    accent: Color(0xFF4CE0B3),
    primaryText: Color(0xFFF2FFFB),
    secondaryText: Color(0xFFCBEFE4),
    defaultParticleStyle: 'aurora',
    particleColor: Color(0xFF8FF5D5),
  ),
  MarkDayThemePalette(
    id: 'cyber_neon_night',
    name: 'Cyber Neon Night',
    gradientColors: [
      Color(0xFF090A1A),
      Color(0xFF1C1547),
      Color(0xFF4A1F8A),
      Color(0xFF00C2FF),
    ],
    glassTint: Color(0x8012142B),
    glassBorder: Color(0x616DF0FF),
    accent: Color(0xFF00F0FF),
    secondaryAccent: Color(0xFFFF3DF0),
    primaryText: Color(0xFFF5F7FF),
    secondaryText: Color(0xFFB8C2F2),
    defaultParticleStyle: 'sparkles',
    particleColor: Color(0xFF6DF0FF),
  ),
  MarkDayThemePalette(
    id: 'midnight_indigo_gold',
    name: 'Midnight Indigo Gold',
    gradientColors: [
      Color(0xFF0B132B),
      Color(0xFF1C2541),
      Color(0xFF3A506B),
      Color(0xFF5BC0BE),
    ],
    glassTint: Color(0x1FFFFFFF),
    glassBorder: Color(0x4DF2CC8F),
    accent: Color(0xFFF2CC8F),
    primaryText: Color(0xFFFAF8F5),
    secondaryText: Color(0xFFD6DEEB),
    defaultParticleStyle: 'stars',
    particleColor: Color(0xFFF2CC8F),
  ),
  MarkDayThemePalette(
    id: 'sage_terracotta_pastel',
    name: 'Sage & Terracotta',
    gradientColors: [
      Color(0xFF263B32),
      Color(0xFF4C6B5A),
      Color(0xFFA8B89E),
      Color(0xFFE6C29F),
    ],
    glassTint: Color(0x38FFFDF8),
    glassBorder: Color(0x66FFFFFF),
    accent: Color(0xFFD97757),
    primaryText: Color(0xFFFFFFFF),
    secondaryText: Color(0xFFF5ECE2),
    defaultParticleStyle: 'botanical',
    particleColor: Color(0xFFF4E4C1),
  ),
];

MarkDayThemePalette resolveThemePalette(String themeId) {
  return kMarkDayThemes.firstWhere(
    (t) => t.id == themeId,
    orElse: () => kMarkDayThemes.first,
  );
}

Color colorFromHex(String hex, {Color fallback = const Color(0xFF3B1228)}) {
  final cleaned = hex.replaceAll('#', '').trim();
  if (cleaned.length == 6) {
    final value = int.tryParse('FF$cleaned', radix: 16);
    if (value != null) return Color(value);
  } else if (cleaned.length == 8) {
    final value = int.tryParse(cleaned, radix: 16);
    if (value != null) return Color(value);
  }
  return fallback;
}

class FontPairing {
  const FontPairing({
    required this.id,
    required this.label,
    required this.displayFamily,
    required this.bodyFamily,
    required this.monoFamily,
  });

  final String id;
  final String label;
  final String displayFamily;
  final String bodyFamily;
  final String monoFamily;
}

const List<FontPairing> kFontPairings = [
  FontPairing(
    id: 'editorial_serif_sans',
    label: 'Editorial Serif + Sans',
    displayFamily: 'Playfair Display',
    bodyFamily: 'Inter',
    monoFamily: 'JetBrains Mono',
  ),
  FontPairing(
    id: 'bold_display_mono',
    label: 'Bold Display + Mono',
    displayFamily: 'Space Grotesk',
    bodyFamily: 'Plus Jakarta Sans',
    monoFamily: 'JetBrains Mono',
  ),
  FontPairing(
    id: 'rounded_friendly',
    label: 'Rounded Friendly',
    displayFamily: 'Fredoka',
    bodyFamily: 'Nunito',
    monoFamily: 'DM Mono',
  ),
  FontPairing(
    id: 'minimal_geometric',
    label: 'Minimal Geometric',
    displayFamily: 'Outfit',
    bodyFamily: 'Inter',
    monoFamily: 'IBM Plex Mono',
  ),
];

FontPairing resolveFontPairing(String id) {
  return kFontPairings.firstWhere(
    (p) => p.id == id,
    orElse: () => kFontPairings.first,
  );
}
