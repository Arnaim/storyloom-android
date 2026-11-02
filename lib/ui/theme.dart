import 'dart:ui';

import 'package:flutter/material.dart';

const List<Color> genreGradients = [
  Color(0xFFFF6B6B), // Punchy Coral
  Color(0xFF8B5CF6), // Electric Violet
  Color(0xFF00C896), // Emerald
  Color(0xFFFFB400), // Amber
  Color(0xFF00B4D8), // Cyan
  Color(0xFFFF6B9D), // Pink
  Color(0xFF8E44AD), // Deep Violet
  Color(0xFF2ECC71), // Green
];

class AppTheme {
  AppTheme._();

  static const espressoInk = Color(0xFF1E1625);
  static const milkCream = Color(0xFFFFFDF6);
  static const punchyCoral = Color(0xFFFF6B6B);
  static const electricViolet = Color(0xFF8B5CF6);
  static const paleLavender = Color(0xFFF5EFFF);
  static const mintMist = Color(0xFFE6FDF5);

  // Dark-mode palette — ink-black canvas, warm plum surfaces, cream text.
  static const inkBlack = Color(0xFF0E0B14);
  static const plumSurface = Color(0xFF1A1426);
  static const mutedViolet = Color(0xFF3A2F4D);

  static ThemeData dark() => _base(Brightness.dark).copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: punchyCoral,
          brightness: Brightness.dark,
          surface: plumSurface,
          secondary: electricViolet,
          tertiary: punchyCoral,
          onSurface: milkCream,
          onSurfaceVariant: paleLavender,
        ),
        scaffoldBackgroundColor: inkBlack,
      );

  static ThemeData light() => _base(Brightness.light).copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: punchyCoral,
          brightness: Brightness.light,
          surface: milkCream,
          secondary: electricViolet,
          tertiary: punchyCoral,
        ),
        scaffoldBackgroundColor: milkCream,
      );

  static ThemeData _base(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: punchyCoral,
      brightness: brightness,
      secondary: electricViolet,
      tertiary: punchyCoral,
      surface: isDark ? plumSurface : milkCream,
      onSurface: isDark ? milkCream : espressoInk,
      onSurfaceVariant: isDark ? paleLavender : espressoInk,
    );

    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      fontFamily: 'Fredoka',
      scaffoldBackgroundColor: isDark ? inkBlack : milkCream,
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
      floatingActionButtonTheme: const FloatingActionButtonThemeData(),
    );
  }

  static TextTheme _textTheme(ColorScheme scheme, bool isDark) {
    final baseFamily = 'DM Sans';
    final displayFamily = 'Fredoka';

    return TextTheme(
      displayLarge: TextStyle(
        fontFamily: displayFamily,
        fontWeight: FontWeight.w900,
        fontSize: 32,
        color: scheme.onSurface,
        letterSpacing: 0.5,
      ),
      displayMedium: TextStyle(
        fontFamily: displayFamily,
        fontWeight: FontWeight.w800,
        fontSize: 24,
        color: scheme.onSurface,
        letterSpacing: 0.3,
      ),
      displaySmall: TextStyle(
        fontFamily: displayFamily,
        fontWeight: FontWeight.w700,
        fontSize: 20,
        color: scheme.onSurface,
        letterSpacing: 0.2,
      ),
      headlineMedium: TextStyle(
        fontFamily: displayFamily,
        fontWeight: FontWeight.w800,
        fontSize: 18,
        color: scheme.onSurface,
        letterSpacing: 0.3,
      ),
      titleLarge: TextStyle(
        fontFamily: displayFamily,
        fontWeight: FontWeight.w700,
        fontSize: 16,
        color: scheme.onSurface,
        letterSpacing: 0.2,
      ),
      bodyLarge: TextStyle(
        fontFamily: baseFamily,
        fontWeight: FontWeight.w400,
        fontSize: 16,
        color: scheme.onSurface,
        height: 1.5,
        letterSpacing: 0.15,
      ),
      bodyMedium: TextStyle(
        fontFamily: baseFamily,
        fontWeight: FontWeight.w400,
        fontSize: 14,
        color: scheme.onSurface,
        height: 1.4,
        letterSpacing: 0.1,
      ),
      bodySmall: TextStyle(
        fontFamily: baseFamily,
        fontWeight: FontWeight.w400,
        fontSize: 12,
        color: scheme.onSurfaceVariant,
        height: 1.3,
        letterSpacing: 0.1,
      ),
      labelLarge: TextStyle(
        fontFamily: displayFamily,
        fontWeight: FontWeight.w700,
        fontSize: 14,
        color: scheme.onSurface,
        letterSpacing: 0.2,
      ),
      labelMedium: TextStyle(
        fontFamily: baseFamily,
        fontWeight: FontWeight.w600,
        fontSize: 12,
        color: scheme.onSurfaceVariant,
        letterSpacing: 0.5,
      ),
      labelSmall: TextStyle(
        fontFamily: baseFamily,
        fontWeight: FontWeight.w600,
        fontSize: 10,
        color: scheme.onSurfaceVariant,
        letterSpacing: 1.0,
      ),
      titleSmall: TextStyle(
        fontFamily: displayFamily,
        fontWeight: FontWeight.w700,
        fontSize: 12,
        color: scheme.onSurface,
        letterSpacing: 0.3,
      ),
    );
  }

  static AppBarTheme _appBarTheme(ColorScheme scheme, bool isDark) => AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
        ),
        iconTheme: IconThemeData(color: scheme.onSurface),
      );

  static CardThemeData _cardTheme(ColorScheme scheme, bool isDark) => CardThemeData(
        elevation: 0,
        clipBehavior: Clip.antiAlias,
color: isDark ? plumSurface : milkCream,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: isDark ? paleLavender : espressoInk, width: 2),
        ),
      );

  static InputDecorationTheme _inputDecorationTheme(ColorScheme scheme, bool isDark) => InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? plumSurface.withValues(alpha: 0.6)
            : milkCream.withValues(alpha: 0.8),
        labelStyle: TextStyle(
            color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600),
        floatingLabelStyle: TextStyle(
            color: scheme.primary, fontWeight: FontWeight.w700),
        hintStyle: TextStyle(color: scheme.onSurfaceVariant.withValues(alpha: 0.6)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: isDark ? paleLavender : espressoInk, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: isDark ? paleLavender : espressoInk, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: punchyCoral, width: 2),
        ),
      );

  static FilledButtonThemeData _filledButtonTheme(ColorScheme scheme, bool isDark) => FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.3),
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
        ),
      );

static OutlinedButtonThemeData _outlinedButtonTheme(ColorScheme scheme, bool isDark) => OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: isDark ? paleLavender : espressoInk, width: 2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      );

  static TextButtonThemeData _textButtonTheme(ColorScheme scheme, bool isDark) => TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      );

  static ChipThemeData _chipTheme(ColorScheme scheme, bool isDark) => ChipThemeData(
        side: BorderSide(color: isDark ? paleLavender : espressoInk, width: 1),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        backgroundColor: scheme.secondaryContainer,
        deleteIconColor: scheme.error,
        labelPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      );

  static TabBarThemeData _tabBarTheme(ColorScheme scheme, bool isDark) => TabBarThemeData(
        labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, letterSpacing: 0.3),
        unselectedLabelStyle:
            TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: scheme.onSurfaceVariant),
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: const UnderlineTabIndicator(
          borderSide: BorderSide(width: 3, color: punchyCoral),
        ),
      );

  static BottomSheetThemeData _bottomSheetTheme(ColorScheme scheme, bool isDark) => BottomSheetThemeData(
        backgroundColor: isDark ? plumSurface : milkCream,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      );

  static DialogThemeData _dialogTheme(ColorScheme scheme, bool isDark) => DialogThemeData(
        backgroundColor: isDark ? plumSurface : milkCream,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 19,
          fontWeight: FontWeight.w800,
        ),
      );

  static ListTileThemeData _listTileTheme(ColorScheme scheme, bool isDark) => ListTileThemeData(
        iconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
      );

  static SnackBarThemeData _snackBarTheme(ColorScheme scheme, bool isDark) => SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? plumSurface : milkCream,
        contentTextStyle: TextStyle(color: isDark ? milkCream : espressoInk),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      );
}

/// Hard, flat geometric shadow — no blur, no offset spread.
BoxDecoration hardShadow({Color? color}) => BoxDecoration(
      boxShadow: [
        BoxShadow(
          color: color ?? AppTheme.espressoInk,
          offset: const Offset(4, 4),
          blurRadius: 0,
        ),
      ],
    );

/// Soft outer glow — deprecated: use hardShadow instead.
BoxDecoration glowCard(Color base) => BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      boxShadow: [
        BoxShadow(
          color: base.withValues(alpha: 0.3),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ],
    );

/// Blurred backdrop layer for covers (frosted-glass feel).
Widget backdropBlur({required Widget child, double sigma = 0.001}) => ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
      child: child,
    );