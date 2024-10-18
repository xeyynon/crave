import 'package:flutter/material.dart';

import 'home_section.dart';

class FeaturesSection extends StatelessWidget {
  const FeaturesSection({super.key});

  static const features = [
    (icon: Icons.route_outlined, label: 'Order tracking'),
    (icon: Icons.apartment_outlined, label: 'Same-hostel matching'),
    (icon: Icons.savings_outlined, label: 'Low fees'),
    (icon: Icons.schedule_outlined, label: 'Flexible earning opportunity'),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return HomeSection(
      title: 'Features',
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Four across when there's room, otherwise two.
          final perRow = constraints.maxWidth >= 640 ? 4 : 2;
          const gap = 16.0;
          final itemWidth =
              (constraints.maxWidth - gap * (perRow - 1)) / perRow;

          return Wrap(
            spacing: gap,
            runSpacing: 24,
            children: [
              for (final f in features)
                SizedBox(
                  width: itemWidth,
                  child: Column(
                    children: [
                      Icon(
                        f.icon,
                        size: 36,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        f.label,
                        textAlign: TextAlign.center,
                        style: textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
