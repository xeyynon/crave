import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/widgets/scroll_page.dart';
import 'order_scope.dart';
import 'order_summary.dart';

/// Summary of the order before placing it: what, from where, to where,
/// and what it costs.
class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  static const sampleNote = 'Sample prices. This is a demo order.';

  static const placeNote =
      'This places a demo order. Nothing is charged or delivered.';

  @override
  Widget build(BuildContext context) {
    final order = OrderScope.of(context);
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
                    'Review your order',
                    style: textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                if (!order.isReady)
                  const _NotReady()
                else ...[
                  if (order.menu.isSample)
                    Text(sampleNote, style: textTheme.bodyMedium),
                  const SizedBox(height: 24),
                  OrderFact(
                    label: 'From',
                    value: '${order.vendor!.name}, ${order.location!.name}',
                  ),
                  OrderFact(label: 'Deliver to', value: order.hostel!),
                  const SizedBox(height: 16),
                  OrderSummary(
                    lines: order.lines,
                    subtotal: order.subtotal,
                    deliveryFee: order.deliveryFee,
                    total: order.total,
                  ),
                  const SizedBox(height: 32),
                  Text(
                    placeNote,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    key: const ValueKey('place-order'),
                    onPressed: () {
                      // A second tap after placing finds an empty order.
                      if (!order.isReady) return;
                      order.placeDemoOrder();
                      context.go(Routes.orderPlaced);
                    },
                    child: const Text('Place order'),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    key: const ValueKey('change-order'),
                    onPressed: () => context.go(Routes.order),
                    child: const Text('Change order'),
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

/// Shown when someone opens the review page before the order is complete.
class _NotReady extends StatelessWidget {
  const _NotReady();

  @override
  Widget build(BuildContext context) {
    final order = OrderScope.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Column(
      key: const ValueKey('review-not-ready'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Your order isn\'t complete yet:', style: textTheme.titleMedium),
        const SizedBox(height: 4),
        for (final p in order.problems)
          Text('• ${p.message}', style: textTheme.bodyLarge),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => context.go(Routes.order),
          child: const Text('Back to your order'),
        ),
      ],
    );
  }
}
