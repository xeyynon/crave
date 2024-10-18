import 'package:flutter/material.dart';

import '../../../app/site_scaffold.dart';
import 'home_section.dart';

class HowItWorksSection extends StatelessWidget {
  const HowItWorksSection({super.key});

  /// The steps, in order.
  static const steps = [
    'Place your order',
    'Nearby students accept',
    'Fast delivery',
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= wideLayoutMinWidth;
    final items = [
      for (var i = 0; i < steps.length; i++)
        _Step(number: i + 1, label: steps[i]),
    ];

    return HomeSection(
      title: 'How it works',
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [for (final item in items) Expanded(child: item)],
            )
          : Column(
              children: [
                for (final item in items)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: item,
                  ),
              ],
            ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.label});

  final int number;
  final String label;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    // Read as one item: "Step 1: Place your order".
    return Semantics(
      label: 'Step $number: $label',
      excludeSemantics: true,
      child: Column(
        children: [
          Text(
            '$number',
            style: textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}
