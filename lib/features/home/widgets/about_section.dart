import 'package:flutter/material.dart';

import 'home_section.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  static const body =
      'Crave is a peer-to-peer, student-driven food delivery system designed '
      'to make food delivery convenient and affordable for students.';

  @override
  Widget build(BuildContext context) {
    return HomeSection(
      title: 'About Crave',
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Text(
          body,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }
}
