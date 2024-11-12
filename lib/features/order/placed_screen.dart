import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/widgets/scroll_page.dart';
import 'demo_tracker.dart';
import 'order_scope.dart';
import 'order_summary.dart';

/// Confirmation after placing a demo order.
class PlacedScreen extends StatelessWidget {
  const PlacedScreen({super.key});

  static const demoNote =
      'This was a demo. No food was ordered, nothing was charged, and nobody '
      'will deliver it.';

  static const savedNote = 'Your demo orders are kept in this browser only.';

  @override
  Widget build(BuildContext context) {
    final order = OrderScope.of(context);
    final placed = order.lastPlaced;
    final textTheme = Theme.of(context).textTheme;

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
                    placed == null
                        ? 'No order placed yet'
                        : 'Demo order placed',
                    style: textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                if (placed == null) ...[
                  Text(
                    'Orders you place appear here.',
                    style: textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () => context.go(Routes.order),
                    child: const Text('Start an order'),
                  ),
                ] else ...[
                  Text(demoNote, style: textTheme.bodyLarge),
                  const SizedBox(height: 4),
                  Text(savedNote, style: textTheme.bodyMedium),
                  const SizedBox(height: 24),
                  OrderFact(label: 'Demo reference', value: placed.reference),
                  OrderFact(
                    label: 'Placed at',
                    value: TimeOfDay.fromDateTime(placed.placedAt)
                        .format(context),
                  ),
                  OrderFact(
                    label: 'From',
                    value: '${placed.vendorName}, ${placed.locationName}',
                  ),
                  OrderFact(label: 'Deliver to', value: placed.hostel),
                  const SizedBox(height: 24),
                  DemoTracker(placed: placed),
                  const SizedBox(height: 24),
                  OrderSummary(
                    lines: placed.lines,
                    subtotal: placed.subtotal,
                    deliveryFee: placed.deliveryFee,
                    total: placed.total,
                  ),
                  const SizedBox(height: 32),
                  FilledButton(
                    key: const ValueKey('new-order'),
                    onPressed: () => context.go(Routes.order),
                    child: const Text('Start a new order'),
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
