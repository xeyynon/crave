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
    final textTheme = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: CraveColors.charcoal),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                '$number. ${question.text}',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (question.pickAllThatApply) ...[
              const SizedBox(height: 4),
              Text(pickAllNote, style: textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}