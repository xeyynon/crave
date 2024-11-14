import 'package:flutter/material.dart';
import 'package:url_launcher/link.dart';

import '../../core/widgets/scroll_page.dart';

/// Survey results: a link to the PDF already published on the Crave
/// website. The file isn't copied into the app (DEC-012).
class SurveyScreen extends StatelessWidget {
  const SurveyScreen({super.key});

  static final pdfUri = Uri.parse('https://crave-self.vercel.app/survey.pdf');

  static const intro =
      'These are the results of our campus survey on student preferences '
      'for campus food delivery.';

  /// Measured 2026-12-08: 3,182,242 bytes.
  static const sizeNote = 'PDF, about 3 MB. Opens in a new tab.';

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
                const SizedBox(height: 24),
                Link(
                  uri: pdfUri,
                  target: LinkTarget.blank,
                  builder: (context, followLink) => FilledButton.icon(
                    key: const ValueKey('survey-pdf'),
                    onPressed: followLink,
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    label: const Text('Open the survey results'),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  sizeNote,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
