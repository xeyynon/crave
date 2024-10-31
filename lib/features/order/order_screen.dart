import 'package:flutter/material.dart';

import '../../core/widgets/scroll_page.dart';
import '../../data/campus.dart';
import '../../models/menu.dart';
import 'menu_item_row.dart';
import 'order_controller.dart';
import 'order_scope.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  static const sampleNote =
      'Sample menu and prices. Ordering is a demo: no food is ordered or '
      'delivered.';

  static const readyNote =
      'Your order is complete. The order summary is being built and is not '
      'available yet.';

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  /// Set when "Review order" is pressed; from then on, missing parts show.
  bool _reviewPressed = false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final order = OrderScope.of(context);
    final location = order.location;
    final vendor = order.vendor;
    final problems = order.problems;

    return ScrollPage(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'Place your order',
                    style: textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (order.menu.isSample) ...[
                  const SizedBox(height: 8),
                  Text(OrderScreen.sampleNote, style: textTheme.bodyMedium),
                ],
                const SizedBox(height: 24),
                const _StepTitle('Food area'),
                RadioGroup<FoodLocation>(
                  groupValue: location,
                  onChanged: (l) {
                    if (l != null) order.selectLocation(l);
                  },
                  child: Column(
                    children: [
                      for (final l in order.menu.locations)
                        RadioListTile<FoodLocation>(
                          key: ValueKey('location-${l.id}'),
                          value: l,
                          title: Text(l.name),
                          contentPadding: EdgeInsets.zero,
                        ),
                    ],
                  ),
                ),
                if (location != null) ...[
                  const SizedBox(height: 16),
                  _StepTitle('Vendor at ${location.name}'),
                  RadioGroup<Vendor>(
                    groupValue: vendor,
                    onChanged: (v) {
                      if (v != null) order.selectVendor(v);
                    },
                    child: Column(
                      children: [
                        for (final v in location.vendors)
                          RadioListTile<Vendor>(
                            key: ValueKey('vendor-${v.id}'),
                            value: v,
                            title: Text(v.name),
                            contentPadding: EdgeInsets.zero,
                          ),
                      ],
                    ),
                  ),
                ],
                if (vendor != null) ...[
                  const SizedBox(height: 16),
                  _StepTitle('Menu at ${vendor.name}'),
                  Text(
                    'Up to ${OrderController.maxPerItem} of each item.',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  for (final item in vendor.items)
                    MenuItemRow(
                      key: ValueKey('item-${item.id}'),
                      item: item,
                      order: order,
                    ),
                  const SizedBox(height: 8),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      switch (order.itemCount) {
                        0 => 'No items chosen yet.',
                        1 => '1 item chosen.',
                        final n => '$n items chosen.',
                      },
                      key: const ValueKey('item-count'),
                      style: textTheme.titleMedium,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                const _StepTitle('Deliver to'),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  key: const ValueKey('hostel'),
                  initialValue: order.hostel,
                  decoration: const InputDecoration(labelText: 'Your hostel'),
                  items: [
                    for (final h in Hostels.all)
                      DropdownMenuItem(value: h, child: Text(h)),
                  ],
                  onChanged: (h) {
                    if (h != null) order.selectHostel(h);
                  },
                ),
                const SizedBox(height: 24),
                if (_reviewPressed && problems.isNotEmpty) ...[
                  _ProblemList(problems),
                  const SizedBox(height: 16),
                ],
                FilledButton(
                  key: const ValueKey('review-order'),
                  onPressed: () => setState(() => _reviewPressed = true),
                  child: const Text('Review order'),
                ),
                if (_reviewPressed && problems.isEmpty) ...[
                  const SizedBox(height: 16),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      OrderScreen.readyNote,
                      key: const ValueKey('ready-note'),
                      style: textTheme.bodyLarge,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// What's still missing, announced to screen readers when it appears.
class _ProblemList extends StatelessWidget {
  const _ProblemList(this.problems);

  final List<OrderProblem> problems;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      liveRegion: true,
      container: true,
      child: Column(
        key: const ValueKey('order-problems'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Before you review your order:',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          for (final p in problems)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 20,
                    color: theme.colorScheme.error,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(p.message, style: theme.textTheme.bodyLarge),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _StepTitle extends StatelessWidget {
  const _StepTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}
