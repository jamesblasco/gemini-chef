import 'package:flutter/material.dart';

/// Centralized Material 3 theme and color tokens for **Chef Gemini**.
abstract final class ChefTheme {
  /// Dark culinary [ColorScheme] used across the entire application.
  static const ColorScheme colorScheme = ColorScheme.dark(
    primary: Color(0xFFF37A08),
    onPrimary: Colors.white,
    primaryContainer: Color(0xFF2B1908),
    onPrimaryContainer: Color(0xFFFDE68A),
    secondary: Color(0xFFFBA43A),
    onSecondary: Color(0xFF1F1200),
    tertiary: Color(0xFF34D399),
    onTertiary: Color(0xFF042F2E),
    error: Color(0xFFF87171),
    onError: Colors.white,
    errorContainer: Color(0xFF2B1215),
    onErrorContainer: Color(0xFFFCA5A5),
    surface: Color(0xFF0A0F1A),
    onSurface: Colors.white,
    onSurfaceVariant: Color(0xFF94A3B8),
    surfaceContainerLowest: Color(0xFF05080F),
    surfaceContainerLow: Color(0xFF0E1525),
    surfaceContainer: Color(0xFF0F172A),
    surfaceContainerHigh: Color(0xFF111827),
    surfaceContainerHighest: Color(0xFF1E293B),
    outline: Color(0xFF64748B),
    outlineVariant: Color(0x14FFFFFF),
    scrim: Colors.black,
  );

  /// Listening-state gradient for the voice HUD indicator.
  static const List<Color> listeningGradient = [Color(0xFF38BDF8), Color(0xFF2563EB)];

  /// Builds the app's [ThemeData] from [colorScheme].
  static ThemeData dark() {
    const bodyText = Color(0xFFE2E8F0);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surfaceContainerLowest,
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainerHigh,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: colorScheme.primary),
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 32,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        headlineMedium: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 28,
          fontWeight: FontWeight.w800,
        ),
        headlineSmall: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 24,
          fontWeight: FontWeight.w800,
        ),
        titleMedium: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
        bodyLarge: const TextStyle(color: bodyText, fontSize: 16, height: 1.5),
        bodyMedium: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 14, height: 1.4),
        bodySmall: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 12),
        labelMedium: TextStyle(
          color: colorScheme.secondary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        labelSmall: TextStyle(
          color: colorScheme.secondary,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

/// Convenience getters for [ThemeData] tokens on [BuildContext].
extension ChefThemeContext on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => theme.colorScheme;
  TextTheme get textTheme => theme.textTheme;
}
