import 'package:flutter/material.dart';

import '../../../app/site_scaffold.dart';
import 'home_section.dart';

class BenefitsSection extends StatelessWidget {
  const BenefitsSection({super.key});

  static const groups = [
    (title: 'For food orderers', points: ['Convenience', 'Fast delivery']),
    (title: 'For deliverers', points: ['Easy earnings', 'Flexible schedules']),
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= wideLayoutMinWidth;
    final items = [
      for (final g in groups) _Group(title: g.title, points: g.points),
    ];

    return HomeSection(
      title: 'Benefits',
      child: wide
          // Each group takes half the row and wraps its own text, so large
          // text sizes never push the second group off the edge.
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: items[0]),
                const SizedBox(width: 48),
                Expanded(child: items[1]),
              ],
            )
          : Column(children: [items[0], const SizedBox(height: 24), items[1]]),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.points});

  final String title;
  final List<String> points;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 8),
        for (final p in points)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text(
              p,
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge,
            ),
          ),
      ],
    );
  }
}
