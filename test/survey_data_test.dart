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

  test('"pick all that apply" counts never exceed 16 per answer', () {
    final multi = results.where((q) => q.pickAllThatApply).toList();
    expect(multi, hasLength(1), reason: 'only question 2 is a checkbox');
    for (final a in multi.single.answers) {
      expect(a.count, inInclusiveRange(0, SurveyResults.responses));
    }
  });

  test('no count is negative and every question has answers', () {
    for (final q in results) {
      expect(q.answers, isNotEmpty, reason: q.text);
      for (final a in q.answers) {
        expect(a.count, greaterThanOrEqualTo(0), reason: a.label);
      }
    }
  });

  test('nothing personal is in the data: no emails or roll numbers', () {
    final all = [
      for (final q in results) ...[q.text, for (final a in q.answers) a.label],
    ].join('\n');
    expect(all, isNot(contains('@')));
    expect(RegExp(r'\d{2}[A-Za-z]{3}\d{4}').hasMatch(all), isFalse);
  });
}
