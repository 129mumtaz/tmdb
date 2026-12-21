import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// Vodex (Video Online Desktop X) Modern Cinematic Dark Theme palette & typography.
class VodexColors {
  const VodexColors._();

  static const Color obsidian = Color(0xFF0A0B0F);
  static const Color surface = Color(0xFF14161F);
  static const Color card = Color(0xFF1C1F2B);
  static const Color crimson = Color(0xFFE50914);
  static const Color crimsonDark = Color(0xFFB20710);
  static const Color amber = Color(0xFFF59E0B);
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);
  static const Color border = Color(0xFF262A3B);
}

class VodexTheme {
  const VodexTheme._();

  static ThemeData dark({bool allowRuntimeFontFetching = true}) {
    GoogleFonts.config.allowRuntimeFetching = allowRuntimeFontFetching;

    final base = ThemeData.dark(useMaterial3: true);
    final fontFamily =
        allowRuntimeFontFetching ? GoogleFonts.plusJakartaSans().fontFamily : null;

    return base.copyWith(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: VodexColors.obsidian,
      colorScheme: const ColorScheme.dark(
        primary: VodexColors.crimson,
        onPrimary: Colors.white,
        secondary: VodexColors.amber,
        onSecondary: Colors.black,
        surface: VodexColors.surface,
        onSurface: VodexColors.textPrimary,
        error: Color(0xFFEF4444),
        onError: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: VodexColors.obsidian,
        foregroundColor: VodexColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: VodexColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: VodexColors.border, width: 1),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: VodexColors.surface,
        selectedColor: VodexColors.crimson,
        disabledColor: VodexColors.surface,
        labelStyle: const TextStyle(
          color: VodexColors.textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        side: const BorderSide(color: VodexColors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: VodexColors.surface,
        hintStyle: const TextStyle(color: VodexColors.textMuted),
        prefixIconColor: VodexColors.textSecondary,
        suffixIconColor: VodexColors.textSecondary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: VodexColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: VodexColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: VodexColors.crimson, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: VodexColors.crimson,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: VodexColors.textPrimary,
          side: const BorderSide(color: VodexColors.border),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textTheme: base.textTheme.apply(
        bodyColor: VodexColors.textPrimary,
        displayColor: VodexColors.textPrimary,
        fontFamily: fontFamily,
      ),
      dividerColor: VodexColors.border,
    );
  }
}

/// Enables mouse drag scrolling on desktop alongside touch/trackpad scrolling.
class VodexScrollBehavior extends MaterialScrollBehavior {
  const VodexScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
        PointerDeviceKind.unknown,
      };
}
