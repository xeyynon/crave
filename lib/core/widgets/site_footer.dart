import 'package:flutter/material.dart';
import 'package:url_launcher/link.dart';

import '../../app/site_scaffold.dart';
import '../../app/theme.dart';

/// Bottom of every page: the Crave brand on the left; who made it, a
/// portfolio link and "Back to top" on the right. Stacks on phones.
class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  static const tagline = 'Campus food delivery by students, for students.';
  static const githubHandle = '@xeyynon';
  static final githubUri = Uri.parse('https://github.com/xeyynon');
  static final portfolioUri = Uri.parse('https://suryapratik.vercel.app/');
  static const muted = Color(0xFFC2C2C2);

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= wideLayoutMinWidth;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: CraveColors.charcoal,
        border: Border(top: BorderSide(color: Colors.white24)),
      ),
      padding: EdgeInsets.symmetric(horizontal: wide ? 48 : 24, vertical: 32),
      child: const _Brand(),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/brand/logo.png',
              width: 36,
              height: 36,
              excludeFromSemantics: true,
            ),
            const SizedBox(width: 10),
            Text(
              'Crave',
              style: textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          SiteFooter.tagline,
          style: textTheme.bodyLarge?.copyWith(color: SiteFooter.muted),
        ),
      ],
    );
  }
}