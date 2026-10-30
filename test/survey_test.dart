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

}