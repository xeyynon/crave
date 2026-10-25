/// One answer option of a survey question and how many people chose it.
class SurveyAnswer {
  const SurveyAnswer(this.label, this.count);

  final String label;
  final int count;
}