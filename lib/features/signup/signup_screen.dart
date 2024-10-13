import 'package:flutter/material.dart';

import '../../core/widgets/page_in_progress.dart';

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PageInProgress(
      title: 'Join as a delivery partner',
      note: 'Sign-up is being built. It is not available yet.',
    );
  }
}
