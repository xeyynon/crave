import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/widgets/scroll_page.dart';
import '../../models/menu.dart';
import 'order_controller.dart';
import 'order_scope.dart';

/// Summary of the order before placing it: what, from where, to where,
/// and what it costs.
class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  static const sampleNote = 'Sample prices. This is a demo order.';

  static const placeNotReady =
      'Placing orders is being built. It is not available yet.';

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
                  _Fact(
                    label: 'From',
                    value: '${order.vendor!.name}, ${order.location!.name}',
                  ),
                  _Fact(label: 'Deliver to', value: order.hostel!),
                  const SizedBox(height: 16),
                  for (final line in order.lines) _LineRow(line),
                  const Divider(height: 32),
                  _MoneyRow(
                    key: const ValueKey('subtotal'),
                    label: 'Items',
                    amount: order.subtotal,
                  ),
                  _MoneyRow(
                    key: const ValueKey('delivery-fee'),
                    label: 'Delivery fee',
                    amount: order.deliveryFee,
                  ),
                  const SizedBox(height: 4),
                  _MoneyRow(
                    key: const ValueKey('total'),
                    label: 'Total',
                    amount: order.total,
                    strong: true,
                  ),
                  const SizedBox(height: 32),
                  const FilledButton(
                    key: ValueKey('place-order'),
                    onPressed: null,
                    child: Text('Place order'),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    placeNotReady,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium,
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

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: value),
          ],
        ),
        style: textTheme.bodyLarge,
      ),
    );
  }
}

const _tabular = [FontFeature.tabularFigures()];

class _LineRow extends StatelessWidget {
  const _LineRow(this.line);

  final OrderLine line;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final item = line.item;

    return Padding(
      key: ValueKey('line-${item.id}'),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${line.quantity} × ${item.name}',
                  style: textTheme.titleMedium,
                ),
                Text(
                  '${item.price.format()} each',
                  style: textTheme.bodyMedium,
                ),
                if (line.note.isNotEmpty)
                  Text(
                    'Instructions: ${line.note}',
                    style: textTheme.bodyMedium?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Text(
            line.total.format(),
            style: textTheme.titleMedium?.copyWith(fontFeatures: _tabular),
          ),
        ],
      ),
    );
  }
}

class _MoneyRow extends StatelessWidget {
  const _MoneyRow({
    super.key,
    required this.label,
    required this.amount,
    this.strong = false,
  });

  final String label;
  final Cents amount;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final base = strong
        ? Theme.of(context).textTheme.titleLarge
        : Theme.of(context).textTheme.bodyLarge;
    final style = base?.copyWith(
      fontWeight: strong ? FontWeight.bold : null,
      fontFeatures: _tabular,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(amount.format(), style: style),
        ],
      ),
    );
  }
}
