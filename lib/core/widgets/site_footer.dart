import 'package:flutter/material.dart';
import 'package:url_launcher/link.dart';

import '../../app/theme.dart';

/// Contact links and credit, at the bottom of every page.
class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  /// Same contacts as the Crave website's footer.
  static final links = [
    (
      label: 'Instagram',
      uri: Uri.parse('https://www.instagram.com/pratiksurya/'),
    ),
    (
      label: 'LinkedIn',
      uri: Uri.parse('https://www.linkedin.com/in/suryapratik/'),
    ),
    (label: 'Email', uri: Uri.parse('mailto:suryapratik12@gmail.com')),
  ];

  static const credit = 'Developed by Surya Pratik';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      color: CraveColors.charcoal,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              for (final link in links)
                // A real web link: opens in a new tab, and right-click /
                // "copy link address" work.
                Link(
                  uri: link.uri,
                  target: LinkTarget.blank,
                  builder: (context, followLink) => TextButton(
                    onPressed: followLink,
                    style: TextButton.styleFrom(
                      foregroundColor: CraveColors.yellow,
                      minimumSize: const Size(48, 48),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        decoration: TextDecoration.underline,
                        decorationColor: CraveColors.yellow,
                      ),
                    ),
                    child: Text(link.label),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            credit,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }
}
