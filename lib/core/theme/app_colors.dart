import 'package:cupertino_ui/cupertino_ui.dart';

/// Semantic adaptive colors following the Stitch Analytical Lab palette & Apple HIG contrast rules.
class AppColors {
  AppColors._();

  // Background hierarchy
  static const CupertinoDynamicColor systemBackground =
      CupertinoDynamicColor.withBrightness(
    color: Color(0xFFF2F5F8),
    darkColor: Color(0xFF0F141A), // Stitch surface_dim
  );
  static const CupertinoDynamicColor secondarySystemBackground =
      CupertinoDynamicColor.withBrightness(
    color: Color(0xFFFFFFFF),
    darkColor: Color(0xFF181C23), // Stitch surface_container_low
  );
  static const CupertinoDynamicColor tertiarySystemBackground =
      CupertinoDynamicColor.withBrightness(
    color: Color(0xFFE9EFF5),
    darkColor: Color(0xFF1C2027), // Stitch surface_container
  );

  static const CupertinoDynamicColor systemGroupedBackground =
      CupertinoDynamicColor.withBrightness(
    color: Color(0xFFF2F5F8),
    darkColor: Color(0xFF0F141A),
  );
  static const CupertinoDynamicColor secondarySystemGroupedBackground =
      CupertinoDynamicColor.withBrightness(
    color: Color(0xFFFFFFFF),
    darkColor: Color(0xFF1C2027), // Stitch surface_container
  );
  static const CupertinoDynamicColor tertiarySystemGroupedBackground =
      CupertinoDynamicColor.withBrightness(
    color: Color(0xFFE9EFF5),
    darkColor: Color(0xFF262A32), // Stitch surface_container_high
  );

  /// Recessed dark well for numeric scale readouts and telemetry tiles.
  static const CupertinoDynamicColor recessedWell =
      CupertinoDynamicColor.withBrightness(
    color: Color(0xFFE5ECF2),
    darkColor: Color(0xFF0A0E15), // Stitch surface_container_lowest
  );

  // Text / Label hierarchy
  static const CupertinoDynamicColor label =
      CupertinoDynamicColor.withBrightness(
    color: Color(0xFF0F141A),
    darkColor: Color(0xFFDFE2EC), // Stitch on_surface
  );
  static const CupertinoDynamicColor secondaryLabel =
      CupertinoDynamicColor.withBrightness(
    color: Color(0xFF475569),
    darkColor: Color(0xFFBDC8D1), // Stitch on_surface_variant
  );
  static const CupertinoDynamicColor tertiaryLabel =
      CupertinoDynamicColor.withBrightness(
    color: Color(0xFF64748B),
    darkColor: Color(0xFF87929A), // Stitch outline
  );
  static const CupertinoDynamicColor quaternaryLabel =
      CupertinoColors.quaternaryLabel;

  // Separator & Borders
  static const CupertinoDynamicColor separator =
      CupertinoDynamicColor.withBrightness(
    color: Color(0xFFD0D8E0),
    darkColor: Color(0xFF3E484F), // Stitch outline_variant
  );
  static const CupertinoDynamicColor opaqueSeparator =
      CupertinoDynamicColor.withBrightness(
    color: Color(0xFFC2CCD6),
    darkColor: Color(0xFF3E484F),
  );

  // Sanzo Wada Perfumery Accents (Midnight Navy + Warm Amber Ochre + Champagne Sand)
  static const CupertinoDynamicColor accent =
      CupertinoDynamicColor.withBrightness(
    color: Color(0xFFB45309), // Deep Amber Ochre (light)
    darkColor: Color(0xFFF59E0B), // Luminous Amber Gold (dark)
  );

  /// High-readability warm champagne-amber ink for inline telemetry & numeric accents.
  static const CupertinoDynamicColor accentInk =
      CupertinoDynamicColor.withBrightness(
    color: Color(0xFF92400E),
    darkColor: Color(0xFFFCD34D),
  );

  static const CupertinoDynamicColor amberRose =
      CupertinoDynamicColor.withBrightness(
    color: Color(0xFFDC2626),
    darkColor: Color(0xFFFFB4AB),
  );

  static const CupertinoDynamicColor goldAccent =
      CupertinoDynamicColor.withBrightness(
    color: Color(0xFFB45309),
    darkColor: Color(0xFFEAE0AC), // Sanzo Wada Champagne Sand
  );

  static const CupertinoDynamicColor naturalGreen =
      CupertinoDynamicColor.withBrightness(
    color: Color(0xFF15803D),
    darkColor: Color(0xFF6EE7B7),
  );

  // Translucent chrome & card borders
  static const CupertinoDynamicColor liquidGlassBg =
      CupertinoDynamicColor.withBrightness(
    color: Color(0x99F3EDE2),
    darkColor: Color(0x800B1628),
  );

  static const CupertinoDynamicColor liquidGlassBorder =
      CupertinoDynamicColor.withBrightness(
    color: Color(0x80FFFFFF),
    darkColor: Color(0x45FFFFFF),
  );

  static const CupertinoDynamicColor cardBorder =
      CupertinoDynamicColor.withBrightness(
    color: Color(0xFFDCD6CC),
    darkColor: Color(0xFF2D3A4F),
  );

  /// High-contrast foreground color for text/icons rendered on [accent] surfaces.
  static Color onAccent(BuildContext context) {
    return CupertinoTheme.brightnessOf(context) == Brightness.dark
        ? const Color(0xFF1A0F00)
        : CupertinoColors.white;
  }
}
