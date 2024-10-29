import 'package:flutter/material.dart';

import '../../core/widgets/scroll_page.dart';
import '../../data/sample_menu.dart';
import '../../models/menu.dart';
import 'menu_item_row.dart';
import 'order_controller.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key, this.menu = sampleMenu});

  final Menu menu;

  static const sampleNote =
      'Sample menu and prices. Ordering is a demo: no food is ordered or '
      'delivered.';

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  late final _order = OrderController(menu: widget.menu);

  @override
  void dispose() {
    _order.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ScrollPage(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 48),
            child: ListenableBuilder(
              listenable: _order,
              builder: (context, _) {
                final location = _order.location;
                final vendor = _order.vendor;

                return Column(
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
                    if (widget.menu.isSample) ...[
                      const SizedBox(height: 8),
                      Text(OrderScreen.sampleNote, style: textTheme.bodyMedium),
                    ],
                    const SizedBox(height: 24),
                    _StepTitle('Food area'),
                    RadioGroup<FoodLocation>(
                      groupValue: location,
                      onChanged: (l) {
                        if (l != null) _order.selectLocation(l);
                      },
                      child: Column(
                        children: [
                          for (final l in widget.menu.locations)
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
                          if (v != null) _order.selectVendor(v);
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
                          order: _order,
                        ),
                      const SizedBox(height: 16),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          switch (_order.itemCount) {
                            0 => 'No items chosen yet.',
                            1 => '1 item chosen.',
                            final n => '$n items chosen.',
                          },
                          key: const ValueKey('item-count'),
                          style: textTheme.titleMedium,
                        ),
                      ),
                      if (_order.itemCount > 0) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Choosing your hostel and confirming is being '
                          'built. It is not available yet.',
                          style: textTheme.bodyLarge,
                        ),
                      ],
                    ],
                  ],
                );
              },
            ),
          ),
        ),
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
