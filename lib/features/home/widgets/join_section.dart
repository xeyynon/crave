import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import 'home_section.dart';

/// Invitation to deliver, near the end of the home page.
class JoinSection extends StatelessWidget {
  const JoinSection({super.key});

  static const body =
      'Earn as you deliver within your own campus. Sign up today!';

  @override
  Widget build(BuildContext context) {
    return HomeSection(
      title: 'Become a delivery partner',
      child: Column(
        children: [
          Text(
            body,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 20),
          FilledButton(
            key: const ValueKey('join-signup'),
            onPressed: () => context.go(Routes.signup),
            child: const Text('Sign up to deliver'),
          ),
        ],
      ),
    );
  }
}
