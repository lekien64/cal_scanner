import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'color_schemes.dart';

class AppDesignTokens extends ThemeExtension<AppDesignTokens> {
  const AppDesignTokens({required this.paddingSmall, required this.paddingMedium, required this.paddingLarge, required this.borderRadiusSmall, required this.borderRadiusMedium, required this.borderRadiusLarge, required this.cardElevation});
  final double paddingSmall, paddingMedium, paddingLarge, borderRadiusSmall, borderRadiusMedium, borderRadiusLarge, cardElevation;
  static const fallback = AppDesignTokens(paddingSmall: 8, paddingMedium: 16, paddingLarge: 24, borderRadiusSmall: 12, borderRadiusMedium: 20, borderRadiusLarge: 28, cardElevation: 0);
  @override
  AppDesignTokens copyWith({double? paddingSmall, double? paddingMedium, double? paddingLarge, double? borderRadiusSmall, double? borderRadiusMedium, double? borderRadiusLarge, double? cardElevation}) => AppDesignTokens(
    paddingSmall: paddingSmall ?? this.paddingSmall, paddingMedium: paddingMedium ?? this.paddingMedium, paddingLarge: paddingLarge ?? this.paddingLarge,
    borderRadiusSmall: borderRadiusSmall ?? this.borderRadiusSmall, borderRadiusMedium: borderRadiusMedium ?? this.borderRadiusMedium,
    borderRadiusLarge: borderRadiusLarge ?? this.borderRadiusLarge, cardElevation: cardElevation ?? this.cardElevation);
  @override
  AppDesignTokens lerp(covariant AppDesignTokens? other, double t) {
    if (other == null) return this;
    double mix(double a, double b) => a + (b - a) * t;
    return AppDesignTokens(paddingSmall: mix(paddingSmall, other.paddingSmall), paddingMedium: mix(paddingMedium, other.paddingMedium), paddingLarge: mix(paddingLarge, other.paddingLarge), borderRadiusSmall: mix(borderRadiusSmall, other.borderRadiusSmall), borderRadiusMedium: mix(borderRadiusMedium, other.borderRadiusMedium), borderRadiusLarge: mix(borderRadiusLarge, other.borderRadiusLarge), cardElevation: mix(cardElevation, other.cardElevation));
  }
}

ThemeData _buildTheme(Brightness brightness, Color seed, AppColorsExtension colors) {
  final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness,
    surface: brightness == Brightness.light ? const Color(0xFFF4F6F1) : const Color(0xFF111915));
  return ThemeData(
    useMaterial3: true, brightness: brightness, colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface, extensions: [colors, AppDesignTokens.fallback],
    appBarTheme: AppBarTheme(backgroundColor: scheme.surface.withValues(alpha: .72), surfaceTintColor: Colors.transparent, foregroundColor: scheme.onSurface, elevation: 0, centerTitle: false),
    cardTheme: CardThemeData(color: scheme.surfaceContainerHighest.withValues(alpha: .62), elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24))),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(backgroundColor: Color(0xFF315C43), foregroundColor: Colors.white),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant.withValues(alpha: .45)),
  );
}
ThemeData buildLightTheme() => _buildTheme(Brightness.light, const Color(0xFF47785A), AppPalettes.light);
ThemeData buildDarkTheme() => _buildTheme(Brightness.dark, const Color(0xFF6EAA83), AppPalettes.dark);

CupertinoThemeData buildCupertinoTheme({required String primaryColorHex}) {
  final hex = primaryColorHex.replaceFirst('#', '');
  final seed = Color(int.parse('ff' + (hex.isEmpty ? '315C43' : hex), radix: 16));
  return CupertinoThemeData(applyThemeToAll: true, primaryColor: seed, primaryContrastingColor: CupertinoColors.white, brightness: Brightness.light, scaffoldBackgroundColor: CupertinoColors.systemBackground, barBackgroundColor: CupertinoColors.systemGrey6);
}
