import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crave/app/theme.dart';
import 'package:crave/data/survey_results.dart';
import 'package:crave/features/survey/widgets/survey_question_card.dart';
import 'package:crave/models/survey.dart';

import 'helpers.dart';

Future<void> showCard(
  WidgetTester tester,
  SurveyQuestion q, {
  int number = 1,
  double width = 390,
}) async {
  useWidth(tester, width, height: 2000);
  await tester.pumpWidget(
    MaterialApp(
      theme: craveTheme,
      home: Scaffold(
        body: SingleChildScrollView(
          child: SurveyQuestionCard(
            number: number,
            question: q,
            responses: SurveyResults.responses,
          ),
        ),
      ),
    ),
  );
}

double barWidth(WidgetTester tester, String label) =>
    tester.getSize(find.byKey(ValueKey('survey-bar:$label'))).width;

void main() {
  final q1 = SurveyResults.questions[0];
  final q2 = SurveyResults.questions[1];

  testWidgets('shows the numbered question, every answer and its count', (
    tester,
  ) async {
    await showCard(tester, q1);
    expect(find.text('1. ${q1.text}'), findsOneWidget);
    for (final a in q1.answers) {
      expect(find.text(a.label), findsOneWidget);
    }
    expect(find.text('8'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('bar length is the count out of 16', (tester) async {
    await showCard(tester, q1);
    final full = tester
        .getSize(
          find
              .ancestor(
                of: find.byKey(const ValueKey('survey-bar:Daily')),
                matching: find.byType(Container),
              )
              .first,
        )
        .width;
    // 2-3 times a week: 8 of 16 -> half the track.
    expect(barWidth(tester, '2-3 times a week'), closeTo(full * 8 / 16, 0.5));
    expect(barWidth(tester, 'Daily'), closeTo(full * 5 / 16, 0.5));
    expect(barWidth(tester, 'Never'), 0, reason: 'nobody chose it');
  });

  testWidgets('"pick more than one" note only on the checkbox question', (
    tester,
  ) async {
    await showCard(tester, q2, number: 2);
    expect(find.text(SurveyQuestionCard.pickAllNote), findsOneWidget);

    await showCard(tester, q1);
    expect(find.text(SurveyQuestionCard.pickAllNote), findsNothing);
  });

  testWidgets('screen readers hear each answer with its count', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await showCard(tester, q1);
    expect(find.bySemanticsLabel('Daily: 5 of 16 people'), findsOneWidget);
    expect(find.bySemanticsLabel('Never: 0 of 16 people'), findsOneWidget);
    expect(
      tester.getSemantics(find.text('1. ${q1.text}')),
      isSemantics(isHeader: true),
    );
    handle.dispose();
  });

  for (final scale in const [1.0, 2.0]) {
    testWidgets('every question fits at 360 px, text size $scale', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (var i = 0; i < SurveyResults.questions.length; i++) {
        await showCard(
          tester,
          SurveyResults.questions[i],
          number: i + 1,
          width: 360,
        );
        expect(tester.takeException(), isNull, reason: 'question ${i + 1}');
      }
    });
  }
}
