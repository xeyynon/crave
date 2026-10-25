/// One answer option of a survey question and how many people chose it.
class SurveyAnswer {
  const SurveyAnswer(this.label, this.count);

  final String label;
  final int count;
}

/// One survey question with its answer options in the form's order.
class SurveyQuestion {
  const SurveyQuestion(
    this.text,
    this.answers, {
    this.pickAllThatApply = false,
  });

  final String text;
  final List<SurveyAnswer> answers;

  /// Checkbox question: one person can pick several answers, so the counts
  /// can add up to more than the number of responses.
  final bool pickAllThatApply;

  int get totalPicks => answers.fold(0, (sum, a) => sum + a.count);
}
