import 'package:flutter/material.dart';

import 'order_scope.dart';
import 'placed_order.dart';

/// The four delivery steps, each with a word (Done / Now / Next), and a
/// button the person presses to move the demo forward.
class DemoTracker extends StatelessWidget {
  const DemoTracker({super.key, required this.placed});

  final PlacedOrder placed;

  static const note =
      'Nobody is really delivering this order. Press the button to see how '
      'each step would look.';

  static const finished = 'Delivered. This demo order is finished.';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final current = placed.step;
    final delivered = current.next == null;

    return Column(
      key: const ValueKey('demo-tracker'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Order status (demo)',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 4),
        Text(note, style: textTheme.bodyMedium),
        const SizedBox(height: 12),
        for (final step in DeliveryStep.values)
          _StepRow(step: step, current: current),
        const SizedBox(height: 8),
        Semantics(
          liveRegion: true,
          child: Text(
            'Current status: ${current.label}',
            key: const ValueKey('current-status'),
            style: textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          key: const ValueKey('next-step'),
          onPressed: delivered
              ? null
              : () =>
                    OrderScope.of(context)
                        .advanceDemoDelivery(reference: placed.reference),
          child: const Text('Next step (demo)'),
        ),
        if (delivered) ...[
          const SizedBox(height: 8),
          Text(
            finished,
            key: const ValueKey('tracker-finished'),
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium,
          ),
        ],
      ],
    );
  }
}

enum _State { done, now, next }

class _StepRow extends StatelessWidget {
  const _StepRow({required this.step, required this.current});

  final DeliveryStep step;
  final DeliveryStep current;

  _State get _state {
    if (step.index < current.index) return _State.done;
    if (step == current) {
      // The last step is "done" once reached, not "now".
      return step.next == null ? _State.done : _State.now;
    }
    return _State.next;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final state = _state;
    final (icon, word) = switch (state) {
      _State.done => (Icons.check_circle, 'Done'),
      _State.now => (Icons.radio_button_checked, 'Now'),
      _State.next => (Icons.radio_button_unchecked, 'Next'),
    };
    final emphasis = state == _State.now ? FontWeight.bold : null;

    return Semantics(
      label: '${step.label}: $word',
      excludeSemantics: true,
      child: Padding(
        key: ValueKey('step-${step.name}'),
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                step.label,
                style: textTheme.bodyLarge?.copyWith(fontWeight: emphasis),
              ),
            ),
            Text(
              word,
              key: ValueKey('step-word-${step.name}'),
              style: textTheme.bodyMedium?.copyWith(fontWeight: emphasis),
            ),
          ],
        ),
      ),
    );
  }
}
