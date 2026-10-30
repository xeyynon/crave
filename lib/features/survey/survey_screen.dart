import 'package:flutter/material.dart';

import '../../core/widgets/scroll_page.dart';
import '../../data/survey_results.dart';
import 'widgets/survey_question_card.dart';

/// Survey results: counts per answer, counted from the response sheets.
/// The original results file holds respondents' contact details, so it is
/// neither bundled nor linked (DEC-014); only the counts are shown.
class SurveyScreen extends StatelessWidget {
  const SurveyScreen({super.key});

  static const intro =
      '${SurveyResults.responses} people answered the Crave survey on campus '
      // Non-breaking space: keeps "8 November" on one line.
      'food delivery (responses up to 8 November 2024).';

  static const privacy =
      'Only the counts are shown. Names, email addresses and answers typed '
      'under "Other" are left out.';

  static const sampleSize =
      'With ${SurveyResults.responses} responses, these numbers show what '
      'this group thought, not the whole campus.';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ScrollPage(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'Survey results',
                    textAlign: TextAlign.center,
                    style: textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  intro,
                  key: const ValueKey('survey-intro'),
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  '$privacy $sampleSize',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                for (final (i, q) in SurveyResults.questions.indexed) ...[
                  if (i > 0) const SizedBox(height: 16),
                  SurveyQuestionCard(
                    key: ValueKey('survey-q${i + 1}'),
                    number: i + 1,
                    question: q,
                    responses: SurveyResults.responses,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
