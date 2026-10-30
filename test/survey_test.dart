import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crave/app/app.dart';
import 'package:crave/app/router.dart';
import 'package:crave/data/survey_results.dart';
import 'package:crave/features/survey/survey_screen.dart';
import 'package:crave/features/survey/widgets/survey_question_card.dart';

import 'helpers.dart';

Future<void> openSurvey(WidgetTester tester, {double width = 390}) async {
  useWidth(tester, width, height: 844);
  await tester.pumpWidget(const CraveApp(initialLocation: Routes.survey));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('survey page says how many answered and what is left out', (
    tester,
  ) async {
    await openSurvey(tester);
    expect(find.text(SurveyScreen.intro), findsOneWidget);
    expect(
      find.text('${SurveyScreen.privacy} ${SurveyScreen.sampleSize}'),
      findsOneWidget,
    );
    expect(SurveyScreen.intro, startsWith('16 people answered'));
  });

  for (final width in const [390.0, 1280.0]) {
    testWidgets('all 10 questions are on the page at ${width}px', (
      tester,
    ) async {
      await openSurvey(tester, width: width);
      for (var i = 1; i <= SurveyResults.questions.length; i++) {
        final card = find.byKey(ValueKey('survey-q$i'));
        await tester.scrollUntilVisible(card, 300, scrollable: pageScroll);
        expect(
          find.descendant(
            of: card,
            matching: find.text('$i. ${SurveyResults.questions[i - 1].text}'),
          ),
          findsOneWidget,
        );
      }
      expect(find.byType(SurveyQuestionCard), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('survey page has no buttons or links to a file', (tester) async {
    await openSurvey(tester);
    expect(find.byType(FilledButton), findsNothing);
    expect(find.byType(OutlinedButton), findsNothing);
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
