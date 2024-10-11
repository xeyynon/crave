import 'package:flutter/material.dart';

/// Brand colours, taken from the Crave website's stylesheet.
/// Use these through [craveTheme]; don't write hex values in widgets.
abstract final class CraveColors {
  /// Page background (the website's yellow).
  static const yellow = Color(0xFFFFDE59);

  /// Accent for highlights and hover/pressed states (the website's orange).
  static const orange = Color(0xFFFF914D);

  /// Secondary brand colour from the logo ring.
  static const teal = Color(0xFF0097B2);

  /// Header, footer and main buttons.
  static const charcoal = Color(0xFF333333);

  /// Body text.
  static const ink = Color(0xFF222222);
}

final craveTheme = ThemeData(
  useMaterial3: true,
  colorScheme: const ColorScheme(
    brightness: Brightness.light,
    primary: CraveColors.charcoal,
    onPrimary: CraveColors.yellow,
    secondary: CraveColors.orange,
    onSecondary: CraveColors.ink,
    tertiary: CraveColors.teal,
    onTertiary: Colors.white,
    error: Color(0xFFB3261E),
    onError: Colors.white,
    surface: CraveColors.yellow,
    onSurface: CraveColors.ink,
  ),
  scaffoldBackgroundColor: CraveColors.yellow,
  appBarTheme: const AppBarTheme(
    backgroundColor: CraveColors.charcoal,
    foregroundColor: CraveColors.yellow,
  ),
);
