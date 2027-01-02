import 'package:flutter/material.dart';

const List<Color> genreGradients = [
  Color(0xFF392D59),
  Color(0xFF293C58),
  Color(0xFF2B514B),
  Color(0xFF4A305D),
  Color(0xFF463A72),
  Color(0xFF56334B),
  Color(0xFF29475B),
  Color(0xFF39334A),
];

class AppTheme {
  AppTheme._();

  // StoryYou midnight-violet color tokens; original widget geometry retained.
  static const charcoal = Color(0xFF38265D);
  static const onCharcoal = Color(0xFFF5F3FF);
  static const deepCharcoal = Color(0xFF25134F);
  static const zincCanvas = Color(0xFFF8F6FC);
  static const softCanvas = Color(0xFFF8F5FF);
  static const raisedSurface = Color(0xFFF5F3FF);
  static const ink = Color(0xFF211B30);
  static const inkDeep = Color(0xFF30205D);
  static const inkMuted = Color(0xFF61586E);
  static const hairline = Color(0xFFD0C6E0);
  static const hairlineStrong = Color(0xFFE5DEEE);
  static const chipGrey = Color(0xFFE9E1FF);

  static const auroraCyan = Color(0xFFC6F9FF);
  static const auroraLilac = Color(0xFFF2D0FF);
  static const auroraCream = Color(0xFFFFFDEA);

  static const inkBlack = Color(0xFF100E19);
  static const danger = Color(0xFFE0527A);
  static const zincSurface = Color(0xFF241E35);

  static ThemeData dark() => _base(Brightness.dark);
  static ThemeData light() => _base(Brightness.light);

  static ThemeData _base(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF9475FF),
      brightness: brightness,
    ).copyWith(
      primary: isDark ? const Color(0xFFC4B5FD) : const Color(0xFF6040C5),
      onPrimary: isDark ? deepCharcoal : Colors.white,
      primaryContainer: isDark ? charcoal : chipGrey,
      onPrimaryContainer: isDark ? const Color(0xFFECE5FF) : inkDeep,
      secondary: isDark ? const Color(0xFFD1B7F5) : const Color(0xFF7651B1),
      onSecondary: isDark ? const Color(0xFF2F1A50) : Colors.white,
      secondaryContainer: isDark ? const Color(0xFF302440) : const Color(0xFFF0E8FF),
      onSecondaryContainer: isDark ? const Color(0xFFEADFFF) : const Color(0xFF35234D),
      tertiary: isDark ? const Color(0xFFF1B8D0) : const Color(0xFF9B3F69),
      onTertiary: isDark ? const Color(0xFF51213A) : Colors.white,
      surface: isDark ? inkBlack : zincCanvas,
      onSurface: isDark ? onCharcoal : ink,
      surfaceContainerHighest: isDark ? zincSurface : const Color(0xFFF0EBF9),
      onSurfaceVariant: isDark ? const Color(0xFFBEB5CF) : inkMuted,
      outline: isDark ? const Color(0xFF494158) : hairline,
      outlineVariant: isDark ? const Color(0xFF302A40) : hairlineStrong,
      error: isDark ? const Color(0xFFFFA8B8) : const Color(0xFFB3204C),
      onError: isDark ? const Color(0xFF4F1023) : Colors.white,
    );

    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      fontFamily: 'HankenGrotesk',
      scaffoldBackgroundColor: isDark ? inkBlack : zincCanvas,
      textTheme: _textTheme(scheme, isDark),
      appBarTheme: _appBarTheme(scheme, isDark),
      cardTheme: _cardTheme(scheme, isDark),
      inputDecorationTheme: _inputDecorationTheme(scheme, isDark),
      filledButtonTheme: _filledButtonTheme(scheme, isDark),
      outlinedButtonTheme: _outlinedButtonTheme(scheme, isDark),
      textButtonTheme: _textButtonTheme(scheme, isDark),
      chipTheme: _chipTheme(scheme, isDark),
      tabBarTheme: _tabBarTheme(scheme, isDark),
      bottomSheetTheme: _bottomSheetTheme(scheme, isDark),
      dialogTheme: _dialogTheme(scheme, isDark),
      listTileTheme: _listTileTheme(scheme, isDark),
      snackBarTheme: _snackBarTheme(scheme, isDark),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 0,
        shape: const StadiumBorder(),
      ),
    );
  }

  static TextTheme _textTheme(ColorScheme scheme, bool isDark) {
    return TextTheme(
      displayLarge: TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 36,
        height: 40 / 36,
        letterSpacing: -0.72,
        color: scheme.onSurface,
      ),
      displayMedium: TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: 32,
        height: 40 / 32,
        color: scheme.onSurface,
      ),
      displaySmall: TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: 30,
        height: 36 / 30,
        color: scheme.onSurface,
      ),
      headlineMedium: TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 24,
        height: 32 / 24,
        color: scheme.onSurface,
      ),
      titleLarge: TextStyle(
        fontWeight: FontWeight.w400,
        fontSize: 18,
        height: 27 / 18,
        color: scheme.onSurface,
      ),
      bodyLarge: TextStyle(
        fontWeight: FontWeight.w400,
        fontSize: 16,
        height: 24 / 16,
        color: scheme.onSurface,
      ),
      bodyMedium: TextStyle(
        fontWeight: FontWeight.w400,
        fontSize: 14,
        height: 20 / 14,
        color: scheme.onSurface,
      ),
      bodySmall: TextStyle(
        fontWeight: FontWeight.w400,
        fontSize: 12,
        height: 16 / 12,
        color: scheme.onSurfaceVariant,
      ),
      labelLarge: TextStyle(
        fontWeight: FontWeight.w400,
        fontSize: 14,
        height: 20 / 14,
        color: scheme.onSurface,
      ),
      labelMedium: TextStyle(
        fontWeight: FontWeight.w400,
        fontSize: 16,
        height: 24 / 16,
        color: scheme.onSurface,
      ),
      labelSmall: TextStyle(
        fontWeight: FontWeight.w500,
        fontSize: 11,
        height: 16 / 11,
        color: scheme.onSurfaceVariant,
      ),
      titleSmall: TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 12,
        height: 16 / 12,
        color: scheme.onSurface,
      ),
    );
  }

  static AppBarTheme _appBarTheme(ColorScheme scheme, bool isDark) => AppBarTheme(
        backgroundColor: scheme.surface,
        elevation: 0,
        centerTitle: false,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(color: scheme.onSurface),
      );

  static CardThemeData _cardTheme(ColorScheme scheme, bool isDark) => CardThemeData(
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        color: scheme.surfaceContainerHighest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: scheme.outline, width: 1),
        ),
      );

  static InputDecorationTheme _inputDecorationTheme(ColorScheme scheme, bool isDark) => InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        labelStyle: TextStyle(
            color: scheme.onSurfaceVariant, fontWeight: FontWeight.w400),
        floatingLabelStyle: TextStyle(
            color: scheme.onSurface, fontWeight: FontWeight.w500),
        hintStyle: TextStyle(color: scheme.onSurfaceVariant.withValues(alpha: 0.6)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outline, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outline, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary, width: 1),
        ),
      );

  static FilledButtonThemeData _filledButtonTheme(ColorScheme scheme, bool isDark) => FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
          minimumSize: const Size(44, 40),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontWeight: FontWeight.w400, fontSize: 14),
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          elevation: 0,
        ),
      );

  static OutlinedButtonThemeData _outlinedButtonTheme(ColorScheme scheme, bool isDark) => OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
          minimumSize: const Size(44, 40),
          side: BorderSide(color: scheme.outline, width: 1),
          shape: const StadiumBorder(),
          foregroundColor: scheme.onSurface,
          textStyle: const TextStyle(fontWeight: FontWeight.w400, fontSize: 14),
        ),
      );

  static TextButtonThemeData _textButtonTheme(ColorScheme scheme, bool isDark) => TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
          foregroundColor: scheme.onSurface,
        ),
      );

  static ChipThemeData _chipTheme(ColorScheme scheme, bool isDark) => ChipThemeData(
        side: BorderSide(color: scheme.outline, width: 1),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        backgroundColor: Colors.transparent,
        selectedColor: scheme.primaryContainer,
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: scheme.onSurfaceVariant,
        ),
        secondaryLabelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: scheme.onPrimaryContainer,
        ),
        shape: const StadiumBorder(),
      );

  static TabBarThemeData _tabBarTheme(ColorScheme scheme, bool isDark) => TabBarThemeData(
        labelColor: scheme.primary,
        unselectedLabelColor: scheme.onSurfaceVariant,
        labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        unselectedLabelStyle:
            TextStyle(fontWeight: FontWeight.w400, fontSize: 14, color: scheme.onSurfaceVariant),
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.label,
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(width: 2, color: scheme.primary),
        ),
      );

  static BottomSheetThemeData _bottomSheetTheme(ColorScheme scheme, bool isDark) => BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerHighest,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      );

  static DialogThemeData _dialogTheme(ColorScheme scheme, bool isDark) => DialogThemeData(
        backgroundColor: scheme.surfaceContainerHighest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      );

  static ListTileThemeData _listTileTheme(ColorScheme scheme, bool isDark) => ListTileThemeData(
        iconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      );

  static SnackBarThemeData _snackBarTheme(ColorScheme scheme, bool isDark) => SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? zincSurface : ink,
        contentTextStyle: const TextStyle(color: onCharcoal),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      );
}

/// Backward-compatible shim.
Color gradientColorFor(String seedText, {Brightness? brightness}) {
  var hash = 0;
  for (final code in seedText.codeUnits) {
    hash = (hash * 31 + code) & 0x7fffffff;
  }
  return genreGradients[hash % genreGradients.length];
}

BoxDecoration hardShadow({Color? color}) => const BoxDecoration();
BoxDecoration glowCard(Color base) => const BoxDecoration();
Widget backdropBlur({required Widget child, double sigma = 0.001}) => child;
