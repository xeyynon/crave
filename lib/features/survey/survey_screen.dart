import 'package:flutter/material.dart';

import '../../core/widgets/scroll_page.dart';
import '../../data/survey_results.dart';

/// Survey results: counts per answer, counted from the response sheets.
class SurveyScreen extends StatelessWidget {
  const SurveyScreen({super.key});

  static const intro =
      '${SurveyResults.responses} people answered the Crave survey on campus '
      // Non-breaking space: keeps "8 November" on one line.
      'food delivery (responses up to 8\u00A0November 2024).';

  static const privacy =
      'Only the counts are shown. Names, email addresses and answers typed '
      'under "Other" are left out.';

  static const sampleSize =
      'With ${SurveyResults.responses} responses, these numbers show what '
      'this group thought, not the whole campus.';

  static const notPublished =
      'The results aren\'t published here yet. The original results file '
      'includes respondents\' contact details, so it needs a version '
      'without them first.';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ScrollPage(
      centered: true,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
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
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge,
                ),
                const SizedBox(height: 12),
                Text(
                  notPublished,
                  key: const ValueKey('survey-not-published'),
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}