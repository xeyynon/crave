import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/site_scaffold.dart';
import 'home_section.dart';

/// Top of the home page: headline, one line, and the two main actions.
/// On wide screens the logo sits beside the text so both buttons stay
/// on the first screen.
class HeroSection extends StatelessWidget {
  const HeroSection({super.key});

  static const headline = 'Your campus food, delivered by peers';

  /// Wide screens break after the comma, so "peers" isn't left alone on
  /// the second line. Screen readers still hear [headline].
  static const headlineWide = 'Your campus food,\ndelivered by peers';

  static const subline =
      'Easier, faster, and cheaper food delivery, exclusively for students.';

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= wideLayoutMinWidth;
    final textTheme = Theme.of(context).textTheme;
    final align = wide ? TextAlign.start : TextAlign.center;

    final text = Column(
      crossAxisAlignment: wide
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Semantics(
          header: true,
          label: headline,
          excludeSemantics: true,
          child: Text(
            wide ? headlineWide : headline,
            key: const ValueKey('hero-headline'),
            textAlign: align,
            style: (wide ? textTheme.displaySmall : textTheme.headlineMedium)
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(height: wide ? 16 : 12),
        Text(subline, textAlign: align, style: textTheme.titleMedium),
        SizedBox(height: wide ? 28 : 20),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: wide ? WrapAlignment.start : WrapAlignment.center,
          children: [
            FilledButton(
              key: const ValueKey('hero-order'),
              onPressed: () => context.go(Routes.order),
              child: const Text('Order now'),
            ),
            OutlinedButton(
              key: const ValueKey('hero-join'),
              onPressed: () => context.go(Routes.signup),
              child: const Text('Become a delivery partner'),
            ),
          ],
        ),
      ],
    );

    final logoSize = wide ? 280.0 : 112.0;
    final logo = Image.asset(
      'assets/brand/logo.png',
      width: logoSize,
      height: logoSize,
      semanticLabel: 'Crave logo',
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: homeContentMaxWidth),
        child: Padding(
          padding: EdgeInsets.fromLTRB(24, wide ? 64 : 20, 24, 24),
          child: wide
              ? Row(
                  children: [
                    Expanded(child: text),
                    const SizedBox(width: 48),
                    logo,
                  ],
                )
              : Column(children: [logo, const SizedBox(height: 16), text]),
        ),
      ),
    );
  }
}
