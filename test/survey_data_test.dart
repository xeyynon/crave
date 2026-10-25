import 'package:flutter_test/flutter_test.dart';

import 'package:crave/data/survey_results.dart';

void main() {
  const results = SurveyResults.questions;

  test('the survey has 10 questions from 16 responses', () {
    expect(results, hasLength(10));
    expect(SurveyResults.responses, 16);
  });

  test('every one-answer question adds up to exactly 16', () {
    for (final q in results.where((q) => !q.pickAllThatApply)) {
      expect(q.totalPicks, SurveyResults.responses, reason: q.text);
    }
  });

}