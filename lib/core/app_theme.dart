import 'package:flutter/material.dart';

/// PlayHub Manager — Apple HIG dark palette.
///
/// Only colors Apple uses in its software (dark mode), verified against
/// the Human Interface Guidelines. Flat black base, frosted-glass
/// surfaces, one green accent. No off-palette color anywhere in this
/// app — not in colors, gradients, glows or shadows.
class AppTheme {
  // Apple systemGreen (dark value) — the single accent: primary actions,
  // available state, focused inputs, nav indicator.
  static const accent = Color(0xFF30D158);

  // Apple backgrounds (dark mode).
  static const systemBackground = Colors.black;
  static const secondaryBackground = Color(0xFF1C1C1E);
  static const tertiaryBackground = Color(0xFF2C2C2E);

  // Apple text.
  static const heading = Color(0xFFFFFFFF); // label
  static const body = Color(0xFFEBEBF5);
  static const secondary = Color(0x99EBEBF5); // secondaryLabel rgba(235,235,245,0.6)
  static const systemGray = Color(0xFF8E8E93);

  // Apple separator.
  static const separator = Color(0xFF38383A);

  // Apple status colors (dark values).
  static const ok = accent; // available
  static const running = Color(0xFFFF9F0A); // systemOrange
  static const paused = Color(0xFFFFD60A); // systemYellow
  static const danger = Color(0xFFFF453A); // systemRed
  static const disabled = systemGray;

  // Glass tokens (Apple frosted glass / Liquid Glass).
  static const glassFill = Color(0x14FFFFFF); // white 8%
  static const glassBorder = Color(0x24FFFFFF); // white 14%
  static const glassTopEdge = Color(0x38FFFFFF); // white 22%

  static ThemeData dark() => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: Colors.transparent,
    colorScheme: const ColorScheme.dark(
      primary: accent,
      secondary: accent,
      surface: secondaryBackground,
      onSurface: body,
    ),
    fontFamily: 'Segoe UI',
    textTheme: const TextTheme(
      displayLarge: TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: heading),
      headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: heading),
      headlineSmall: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: heading),
      titleLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: heading),
      titleMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: heading),
      bodyLarge: TextStyle(fontSize: 17, color: body),
      bodyMedium: TextStyle(fontSize: 16, color: body),
      labelLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: heading),
    ),
    cardTheme: CardTheme(
      color: glassFill,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: glassBorder),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: glassFill,
      labelStyle: const TextStyle(color: secondary, fontSize: 16),
      hintStyle: const TextStyle(color: secondary, fontSize: 16),
      helperStyle: const TextStyle(color: secondary, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: glassBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: glassBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: accent, width: 2),
      ),
    ),
    dialogTheme: DialogTheme(
      backgroundColor: const Color(0xEB1C1C1E),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: glassBorder),
      ),
      titleTextStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: heading),
      contentTextStyle: const TextStyle(fontSize: 16, color: body),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.transparent,
      modalBackgroundColor: Colors.transparent,
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      backgroundColor: glassFill,
      indicatorColor: accent.withOpacity(0.25),
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: heading),
      ),
      iconTheme: WidgetStateProperty.all(
        const IconThemeData(color: heading, size: 26),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: heading,
        minimumSize: const Size(0, 52),
        elevation: 6,
        shadowColor: accent.withOpacity(0.45),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Color(0xFF1C1C1E),
      contentTextStyle: TextStyle(fontSize: 16, color: body),
    ),
  );
}
