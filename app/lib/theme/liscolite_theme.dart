import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

enum LiscoliteAccent { cyan, green, orange }

final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.dark);
final accentColorProvider = StateProvider<LiscoliteAccent>(
  (ref) => LiscoliteAccent.cyan,
);

class LiscoliteTheme {
  static Color _accent(LiscoliteAccent a) {
    switch (a) {
      case LiscoliteAccent.cyan:
        return const Color(0xFF00FFC8);
      case LiscoliteAccent.green:
        return const Color(0xFF39FF14);
      case LiscoliteAccent.orange:
        return const Color(0xFFFF6B00);
    }
  }

  static TextTheme _text(Color base, Color accent) {
    return TextTheme(
      displayLarge: GoogleFonts.orbitron(
        fontSize: 40,
        fontWeight: FontWeight.bold,
        color: accent,
        letterSpacing: 6,
      ),
      titleLarge: GoogleFonts.orbitron(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: base,
        letterSpacing: 2,
      ),
      titleMedium: GoogleFonts.orbitron(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: base,
        letterSpacing: 1.5,
      ),
      bodyMedium: GoogleFonts.jetBrainsMono(fontSize: 13, color: base),
      bodySmall: GoogleFonts.jetBrainsMono(
        fontSize: 11,
        color: base.withOpacity(0.7),
      ),
      labelLarge: GoogleFonts.orbitron(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: base,
        letterSpacing: 2,
      ),
    );
  }

  static ThemeData dark(LiscoliteAccent accent) {
    final a = _accent(accent);
    const bg = Color(0xFF0A0E14);
    const surface = Color(0xFF11161F);
    const text = Color(0xFFE6EDF3);

    final scheme =
        ColorScheme.fromSeed(
          seedColor: a,
          brightness: Brightness.dark,
        ).copyWith(
          primary: a,
          secondary: a.withOpacity(0.7),
          surface: surface,
          onSurface: text,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      textTheme: _text(text, a),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        elevation: 0,
        titleTextStyle: GoogleFonts.orbitron(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: a,
          letterSpacing: 4,
        ),
        iconTheme: IconThemeData(color: a),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: a.withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: a.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: a, width: 2),
        ),
        labelStyle: TextStyle(color: a.withOpacity(0.7)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: a,
          foregroundColor: bg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: GoogleFonts.orbitron(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        ),
      ),
      dividerColor: a.withOpacity(0.15),
    );
  }

  static ThemeData light(LiscoliteAccent accent) {
    final a = _accent(accent);
    const bg = Color(0xFFF5F7FA);
    const surface = Color(0xFFFFFFFF);
    const text = Color(0xFF1A1F2E);

    final scheme = ColorScheme.fromSeed(
      seedColor: a,
      brightness: Brightness.light,
    ).copyWith(primary: a, secondary: a, surface: surface, onSurface: text);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      textTheme: _text(text, a),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        elevation: 0,
        titleTextStyle: GoogleFonts.orbitron(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: text,
          letterSpacing: 4,
        ),
        iconTheme: const IconThemeData(color: text),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: text.withOpacity(0.2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: text.withOpacity(0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: a, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: a,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: GoogleFonts.orbitron(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        ),
      ),
      dividerColor: text.withOpacity(0.1),
    );
  }
}
