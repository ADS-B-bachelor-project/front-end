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
