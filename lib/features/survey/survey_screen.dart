import 'package:flutter/material.dart';

import '../../core/widgets/scroll_page.dart';

/// Survey results. The original results file holds respondents' contact
/// details, so it is neither bundled nor linked (DEC-014).
class SurveyScreen extends StatelessWidget {
  const SurveyScreen({super.key});

  static const intro =
      'We ran a campus survey on student preferences for campus food '
      'delivery.';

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
