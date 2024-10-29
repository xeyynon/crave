import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/menu.dart';
import 'order_controller.dart';

/// One menu item: name, price, a quantity stepper, and an optional
/// instructions box once the item is in the order.
class MenuItemRow extends StatelessWidget {
  const MenuItemRow({super.key, required this.item, required this.order});

  final MenuItem item;
  final OrderController order;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final quantity = order.quantityOf(item);
    final atMax = quantity >= OrderController.maxPerItem;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name, style: textTheme.titleMedium),
                    Text(item.price.format(), style: textTheme.bodyMedium),
                  ],
                ),
              ),
              IconButton(
                key: ValueKey('minus-${item.id}'),
                tooltip: 'Remove one ${item.name}',
                onPressed: quantity == 0 ? null : () => order.decrement(item),
                icon: const Icon(Icons.remove_circle_outline),
              ),
              SizedBox(
                width: 32,
                child: Semantics(
                  label: '$quantity ${item.name}',
                  excludeSemantics: true,
                  child: Text(
                    '$quantity',
                    key: ValueKey('qty-${item.id}'),
                    textAlign: TextAlign.center,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              IconButton(
                key: ValueKey('plus-${item.id}'),
                tooltip: atMax
                    ? 'No more than ${OrderController.maxPerItem} '
                          '${item.name}'
                    : 'Add one ${item.name}',
                onPressed: atMax ? null : () => order.increment(item),
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
          if (quantity > 0) ...[
            const SizedBox(height: 8),
            TextFormField(
              key: ValueKey('note-${item.id}'),
              initialValue: order.noteOf(item),
              onChanged: (text) => order.setNote(item, text),
              maxLength: OrderController.maxNoteLength,
              maxLengthEnforcement: MaxLengthEnforcement.enforced,
              decoration: InputDecoration(
                labelText: 'Instructions for ${item.name} (optional)',
                hintText: 'For example: less spicy',
              ),
            ),
          ],
        ],
      ),
    );
  }
}
