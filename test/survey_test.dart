import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crave/app/app.dart';
import 'package:crave/app/router.dart';
import 'package:crave/features/survey/survey_screen.dart';

import 'helpers.dart';

void main() {
  testWidgets('survey page says why results are not shown, with no link', (
    tester,
  ) async {
    useWidth(tester, 390, height: 844);
    await tester.pumpWidget(const CraveApp(initialLocation: Routes.survey));
    await tester.pumpAndSettle();

    expect(find.text(SurveyScreen.intro), findsOneWidget);
    expect(find.text(SurveyScreen.notPublished), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
  });

  test('no part of the app points to the survey PDF', () {
    // The PDF holds respondents' email addresses (checked 2026-12-08).
    final hits = <String>[];
    for (final dir in ['lib', 'web']) {
      for (final f in Directory(
        dir,
      ).listSync(recursive: true).whereType<File>()) {
        if (!f.path.endsWith('.dart') && !f.path.endsWith('.html')) continue;
        if (f.readAsStringSync().contains('survey.pdf')) hits.add(f.path);
      }
    }
    expect(hits, isEmpty);
  });
}
