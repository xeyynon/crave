import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/widgets/scroll_page.dart';
import 'order_controller.dart';
import 'order_scope.dart';
import 'placed_order.dart';

/// My orders: every placed demo order kept in this browser, newest first.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  static const keptNote =
      'Demo orders are kept in this browser only. The latest '
      '${OrderController.historyLimit} are kept; older ones are removed.';

  @override
  Widget build(BuildContext context) {
    final order = OrderScope.of(context);
    final history = order.history;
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
                    'My orders',
                    style: textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(keptNote, style: textTheme.bodyMedium),
                const SizedBox(height: 24),
                if (history.isEmpty) ...[
                  Text(
                    'No demo orders yet. Orders you place appear here.',
                    key: const ValueKey('history-empty'),
                    style: textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () => context.go(Routes.order),
                    child: const Text('Start an order'),
                  ),
                ] else ...[
                  Text(
                    history.length == 1
                        ? '1 demo order'
                        : '${history.length} demo orders',
                    key: const ValueKey('history-count'),
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  for (final placed in history) _HistoryRow(placed),
                  const SizedBox(height: 24),
                  OutlinedButton(
                    key: const ValueKey('clear-history'),
                    onPressed: () => _confirmClear(context, history.length),
                    child: const Text('Clear order history'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context, int count) async {
    final order = OrderScope.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear order history?'),
        content: Text(
          'This removes ${count == 1 ? 'your 1 demo order' : 'all $count demo orders'} '
          'from this browser. It can\'t be undone. An order you\'re still '
          'building is kept.',
        ),
        actions: [
          TextButton(
            key: const ValueKey('clear-cancel'),
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep my orders'),
          ),
          FilledButton(
            key: const ValueKey('clear-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear history'),
          ),
        ],
      ),
    );
    if (yes == true) order.clearHistory();
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow(this.placed);

  final PlacedOrder placed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final localizations = MaterialLocalizations.of(context);
    final when =
        '${localizations.formatMediumDate(placed.placedAt)}, '
        '${TimeOfDay.fromDateTime(placed.placedAt).format(context)}';
    final items = placed.itemCount == 1
        ? '1 item'
        : '${placed.itemCount} items';

    return MergeSemantics(
      child: InkWell(
        key: ValueKey('history-${placed.reference}'),
        onTap: () => context.go('${Routes.orders}/${placed.reference}'),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${placed.vendorName}, ${placed.locationName}',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '$items, ${placed.total.format()}',
                      style: textTheme.bodyLarge,
                    ),
                    Text('Placed $when', style: textTheme.bodyMedium),
                    Text(
                      'Status (demo): ${placed.step.label}',
                      style: textTheme.bodyMedium,
                    ),
                    Text(
                      'Demo reference: ${placed.reference}',
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
