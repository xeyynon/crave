import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/widgets/scroll_page.dart';
import 'demo_tracker.dart';
import 'order_scope.dart';
import 'order_summary.dart';
import 'placed_order.dart';

/// One placed demo order: right after placing it (no [reference], shows the
/// latest), or from My orders (with its [reference]).
class PlacedScreen extends StatelessWidget {
  const PlacedScreen({super.key, this.reference});

  final String? reference;

  static const demoNote =
      'This was a demo. No food was ordered, nothing was charged, and nobody '
      'will deliver it.';

  static const savedNote = 'Your demo orders are kept in this browser only.';

  @override
  Widget build(BuildContext context) {
    final order = OrderScope.of(context);
    final ref = reference;
    final placed = ref == null
        ? order.lastPlaced
        : order.placedByReference(ref);
    final textTheme = Theme.of(context).textTheme;

    final String heading;
    if (placed == null) {
      heading = ref == null ? 'No order placed yet' : 'Order not found';
    } else {
      heading = ref == null
          ? 'Demo order placed'
          : 'Demo order ${placed.reference}';
    }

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
                    heading,
                    style: textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                if (placed == null)
                  ..._missing(context, ref)
                else
                  ..._details(context, placed, fromHistory: ref != null),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _missing(BuildContext context, String? ref) {
    final textTheme = Theme.of(context).textTheme;
    return [
      Text(
        ref == null
            ? 'Orders you place appear here.'
            : 'There is no demo order $ref in this browser. It may have been '
                  'cleared, or placed in another browser.',
        style: textTheme.bodyLarge,
      ),
      const SizedBox(height: 24),
      FilledButton(
        onPressed: () => context.go(ref == null ? Routes.order : Routes.orders),
        child: Text(ref == null ? 'Start an order' : 'Go to My orders'),
      ),
    ];
  }

  List<Widget> _details(
    BuildContext context,
    PlacedOrder placed, {
    required bool fromHistory,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final localizations = MaterialLocalizations.of(context);
    final when =
        '${localizations.formatMediumDate(placed.placedAt)}, '
        '${TimeOfDay.fromDateTime(placed.placedAt).format(context)}';

    return [
      Text(demoNote, style: textTheme.bodyLarge),
      const SizedBox(height: 4),
      Text(savedNote, style: textTheme.bodyMedium),
      const SizedBox(height: 24),
      OrderFact(label: 'Demo reference', value: placed.reference),
      OrderFact(label: 'Placed', value: when),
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
      const SizedBox(height: 12),
      OutlinedButton(
        key: const ValueKey('to-my-orders'),
        onPressed: () => context.go(Routes.orders),
        child: Text(fromHistory ? 'Back to My orders' : 'See all my orders'),
      ),
    ];
  }
}
