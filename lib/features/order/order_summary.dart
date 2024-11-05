import 'package:flutter/material.dart';

import '../../models/menu.dart';
import 'order_controller.dart';

/// "Label: value" line, e.g. "Deliver to: LH 4".
class OrderFact extends StatelessWidget {
  const OrderFact({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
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
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }
}

/// The order's lines, then Items, Delivery fee and Total. Used on the
/// review page and the confirmation page so both show the same thing.
class OrderSummary extends StatelessWidget {
  const OrderSummary({
    super.key,
    required this.lines,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
  });

  final List<OrderLine> lines;
  final Cents subtotal;
  final Cents deliveryFee;
  final Cents total;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final line in lines) _LineRow(line),
        const Divider(height: 32),
        _MoneyRow(
          key: const ValueKey('subtotal'),
          label: 'Items',
          amount: subtotal,
        ),
        _MoneyRow(
          key: const ValueKey('delivery-fee'),
          label: 'Delivery fee',
          amount: deliveryFee,
        ),
        const SizedBox(height: 4),
        _MoneyRow(
          key: const ValueKey('total'),
          label: 'Total',
          amount: total,
          strong: true,
        ),
      ],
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
