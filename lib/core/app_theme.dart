import 'package:flutter/material.dart';

class AppTheme {
  static const navy = Color(0xFF081226);
  static const panel = Color(0xFF101D38);
  static const blue = Color(0xFF2E7CF6);
  static const cyan = Color(0xFF00D4FF);

  static ThemeData dark() => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: navy,
    colorScheme: const ColorScheme.dark(primary: blue, secondary: cyan, surface: panel),
    fontFamily: 'Segoe UI',
    cardTheme: CardTheme(color: panel.withOpacity(.88), elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: const BorderSide(color: Color(0x332E7CF6)))),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: panel, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
    ),
  );
}
