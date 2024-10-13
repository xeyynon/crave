import 'package:flutter/material.dart';

import '../../core/widgets/page_in_progress.dart';

class SurveyScreen extends StatelessWidget {
  const SurveyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PageInProgress(
      title: 'Survey results',
      note: 'The survey results page is being built.',
    );
  }
}
