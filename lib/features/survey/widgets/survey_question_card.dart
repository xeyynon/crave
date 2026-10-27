import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../models/survey.dart';

/// One survey question with a horizontal bar per answer.
class SurveyQuestionCard extends StatelessWidget {
  const SurveyQuestionCard({
    super.key,
    required this.number,
    required this.question,
    required this.responses,
  });

  final int number;
  final SurveyQuestion question;
  final int responses;

  static const pickAllNote = 'People could pick more than one answer.';
  static const track = Color(0xFFE6E6E6);

  /// What a screen reader says for one answer.
  static String spoken(SurveyAnswer a, int responses) =>
      '${a.label}: ${a.count} of $responses '
      '${responses == 1 ? 'person' : 'people'}';

  @override
  Widget build(BuildContext context) {
    return Text('$number. ${question.text}');
  }
}