import 'package:flutter/material.dart';

import 'doink_colors.dart';

abstract final class DoinkTheme {
  static ThemeData get dark {
    const scheme = ColorScheme.dark(
      primary: DoinkColors.accent,
      secondary: DoinkColors.accentMuted,
      surface: DoinkColors.surface,
      error: Color(0xFFE36D61),
      onPrimary: DoinkColors.background,
      onSurface: DoinkColors.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: DoinkColors.background,
      dividerColor: DoinkColors.line,
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: DoinkColors.background,
        foregroundColor: DoinkColors.textPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: DoinkColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: DoinkColors.line),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: DoinkColors.surface,
        indicatorColor: DoinkColors.accent.withValues(alpha: 0.14),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 10,
            letterSpacing: 1.1,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? DoinkColors.accent
                : DoinkColors.textSecondary,
          ),
        ),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: DoinkColors.textPrimary,
          fontSize: 27,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.4,
        ),
        titleLarge: TextStyle(
          color: DoinkColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
        bodyMedium: TextStyle(
          color: DoinkColors.textPrimary,
          fontSize: 14,
          height: 1.45,
        ),
        bodySmall: TextStyle(
          color: DoinkColors.textSecondary,
          fontSize: 11,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
