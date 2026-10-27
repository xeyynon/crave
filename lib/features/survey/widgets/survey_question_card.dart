import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../models/survey.dart';

/// One survey question with a horizontal bar per answer.
///
/// Every bar is measured against the number of responses, so bars can be
/// compared across questions. One colour for all bars (one series); the
/// count is written beside each bar, never inside it.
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

  /// Unfilled part of a bar: light enough to stay in the background.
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
            const SizedBox(height: 12),
            for (final a in question.answers)
              _AnswerRow(answer: a, responses: responses),
          ],
        ),
      ),
    );
  }
}

class _AnswerRow extends StatelessWidget {
  const _AnswerRow({required this.answer, required this.responses});

  final SurveyAnswer answer;
  final int responses;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final share = responses == 0 ? 0.0 : answer.count / responses;

    return Semantics(
      label: SurveyQuestionCard.spoken(answer, responses),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(answer.label, style: textTheme.bodyLarge),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 12,
                    color: SurveyQuestionCard.track,
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      key: ValueKey('survey-bar:${answer.label}'),
                      widthFactor: share.clamp(0.0, 1.0),
                      heightFactor: 1,
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          color: CraveColors.charcoal,
                          // Square at the baseline, rounded at the data end.
                          borderRadius: BorderRadius.horizontal(
                            right: Radius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Wide enough for "16" so the bars line up.
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 24),
                  child: Text(
                    '${answer.count}',
                    textAlign: TextAlign.end,
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
