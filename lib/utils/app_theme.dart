// lib/utils/app_theme.dart
// Central theme definition — change colors/typography here once.

import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  // ── Brand colors ──────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF1A73E8);       // Blue accent
  static const Color danger  = Color(0xFFE53935);       // Red close button / error
  static const Color warning = Color(0xFFFF6D00);       // Orange "Not Specified"
  static const Color surface = Color(0xFFFFFFFF);       // Panel background
  static const Color mapBg   = Color(0xFFB8D4E8);       // Map water colour
  static const Color textPrimary   = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color divider = Color(0xFFE0E0E0);
  static const Color rowBg   = Color(0xFFF5F5F5);

  // ── Panel sizing ──────────────────────────────────────────────────────────
  static const double panelWidth      = 390.0;
  static const double panelWidthMobile = double.infinity;
  static const double panelRadius     = 12.0;
  static const double panelElevation  = 8.0;

  // ── Typography ────────────────────────────────────────────────────────────
  static const TextStyle titleStyle = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.bold,
    color: textPrimary,
    letterSpacing: 0.2,
  );
  static const TextStyle labelStyle = TextStyle(
    fontSize: 12,
    color: textSecondary,
    fontWeight: FontWeight.w400,
  );
  static const TextStyle valueStyle = TextStyle(
    fontSize: 12,
    color: textPrimary,
    fontWeight: FontWeight.w500,
  );
  static const TextStyle warningStyle = TextStyle(
    fontSize: 12,
    color: warning,
    fontWeight: FontWeight.w500,
  );
  static const TextStyle sectionHeaderStyle = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: textPrimary,
  );

  // ── Material ThemeData ────────────────────────────────────────────────────
  static ThemeData get themeData => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: mapBg,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF2C2C2C),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: surface,
          elevation: panelElevation,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(panelRadius),
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: divider,
          thickness: 0.8,
          space: 0,
        ),
        fontFamily: 'Roboto',
      );
}


// lib/utils/app_theme.dar

class AppTheme2 {
  AppTheme2._();

  // ── Dark palette ───────────────────────────────────────────────────────────
  static const Color bg          = Color(0xFF0D1117);   // deep dark
  static const Color surface     = Color(0xFF161B22);   // card bg
  static const Color surfaceAlt  = Color(0xFF21262D);   // row alt
  static const Color border      = Color(0xFF30363D);
  static const Color primary     = Color(0xFF58A6FF);   // blue accent
  static const Color success     = Color(0xFF3FB950);   // green
  static const Color warning     = Color(0xFFD29922);   // amber
  static const Color danger      = Color(0xFFF85149);   // red
  static const Color textPrimary = Color(0xFFE6EDF3);
  static const Color textSecond  = Color(0xFF8B949E);
  static const Color textMuted   = Color(0xFF484F58);

  // Message type tag colours
  static Color tagColor(String msgType) {
    switch (msgType.toUpperCase()) {
      // case 'AIRBORNE_POSITION': return const Color(0xFF1F6FEB);
      // case 'AIRBORNE_VELOCITY': return const Color(0xFF388BFD);
      // case 'IDENTIFICATION':    return const Color(0xFF2EA043);
      // case 'SURFACE_POSITION':  return const Color(0xFF9E6A03);
      // case 'OPERATIONAL_STATUS':return const Color(0xFF6E40C9);
      // case 'MESSAGETYPE':return const Color.fromARGB(255, 16, 168, 210);
      default:                  return const Color(0xFF484F58);
    }
  }

  static ThemeData get themeData => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: bg,
    colorScheme: const ColorScheme.dark(
      surface: surface,
      primary: primary,
      error: danger,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: surface,
      foregroundColor: textPrimary,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: textPrimary,
        fontSize: 17,
        fontWeight: FontWeight.w600,
      ),
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: border, width: 1),
      ),
    ),
    dividerTheme: const DividerThemeData(color: border, thickness: 1, space: 0),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: surface,
      selectedItemColor: primary,
      unselectedItemColor: textSecond,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
  );
}