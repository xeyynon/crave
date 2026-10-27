import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crave/app/theme.dart';
import 'package:crave/core/widgets/site_footer.dart';
import 'package:crave/features/survey/widgets/survey_question_card.dart';

/// WCAG contrast ratio between two opaque colours (1 to 21).
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final (hi, lo) = la > lb ? (la, lb) : (lb, la);
  return (hi + 0.05) / (lo + 0.05);
}

/// Hovered text boxes get a light grey fill, measured at #F5F5F5 in the
/// browser (2026-12-08). The test uses a darker grey as a safety margin.
const hoveredFill = Color(0xFFEBEBEB);

void main() {
  final s = craveTheme.colorScheme;

  // Text needs 4.5:1 (WCAG AA). Each pair is text on the background it
  // actually appears on in the app.
  final pairs = {
    'body text on the page': (s.onSurface, s.surface),
    'button text on a dark button': (s.onPrimary, s.primary),
    'header link on the header': (CraveColors.yellow, CraveColors.charcoal),
    'error message on the page': (s.error, s.surface),
    'error label in a white text box': (s.error, Colors.white),
    'error label in a hovered text box': (s.onErrorContainer, hoveredFill),
    'typed text in a hovered text box': (s.onSurface, hoveredFill),
    'footer credit on the footer': (Colors.white, CraveColors.charcoal),
    'footer secondary text on the footer': (
      SiteFooter.muted,
      CraveColors.charcoal,
    ),
    'survey text on its white card': (s.onSurface, Colors.white),
  };

  // Bars aren't text: they need 3:1 (WCAG non-text contrast) against what
  // they sit on.
  final shapes = {
    'survey bar on the white card': (CraveColors.charcoal, Colors.white),
    'survey bar on its empty track': (
      CraveColors.charcoal,
      SurveyQuestionCard.track,
    ),
  };

  for (final entry in shapes.entries) {
    test('${entry.key} stands out (3:1 or more)', () {
      final (shape, background) = entry.value;
      expect(contrast(shape, background), greaterThanOrEqualTo(3));
    });
  }

  for (final entry in pairs.entries) {
    test('${entry.key} is readable (4.5:1 or more)', () {
      final (text, background) = entry.value;
      expect(
        contrast(text, background),
        greaterThanOrEqualTo(4.5),
        reason: '${contrast(text, background).toStringAsFixed(2)}:1',
      );
    });
  }

  test('no "on" colour silently falls back to white on a light background', () {
    // The bug this guards against: onErrorContainer defaulted to white.
    expect(contrast(s.onErrorContainer, s.errorContainer), greaterThan(4.5));
  });
}
