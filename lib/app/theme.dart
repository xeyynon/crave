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
  // Bundled in assets/fonts (see pubspec.yaml); never fetched from Google.
  fontFamily: 'Roboto',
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
    // Without these, Flutter falls back to onError (white) for the label of
    // a hovered text box that has an error: white on light grey, unreadable.
    errorContainer: Color(0xFFF9DEDC),
    onErrorContainer: Color(0xFF410E0B),
    surface: CraveColors.yellow,
    onSurface: CraveColors.ink,
  ),
  scaffoldBackgroundColor: CraveColors.yellow,
  appBarTheme: const AppBarTheme(
    backgroundColor: CraveColors.charcoal,
    foregroundColor: CraveColors.yellow,
  ),
  // Buttons are at least 48 px tall so they're easy to tap on phones.
  filledButtonTheme: FilledButtonThemeData(style: _buttonShape),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: _buttonShape.copyWith(
      foregroundColor: const WidgetStatePropertyAll(CraveColors.charcoal),
      side: const WidgetStatePropertyAll(
        BorderSide(color: CraveColors.charcoal, width: 2),
      ),
    ),
  ),
  // Text boxes: white so typed text reads clearly on the yellow page.
  inputDecorationTheme: const InputDecorationTheme(
    // Hints and errors may wrap; one line cut them off on phones.
    helperMaxLines: 3,
    errorMaxLines: 3,
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(),
    enabledBorder: OutlineInputBorder(
      borderSide: BorderSide(color: CraveColors.charcoal),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: BorderSide(color: CraveColors.charcoal, width: 2),
    ),
  ),
);

final _buttonShape = ButtonStyle(
  minimumSize: const WidgetStatePropertyAll(Size(64, 48)),
  padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 24)),
  textStyle: const WidgetStatePropertyAll(
    TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
  ),
  shape: WidgetStatePropertyAll(
    RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
  ),
);
