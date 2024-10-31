import 'package:flutter/widgets.dart';

import 'order_controller.dart';

/// Makes the one in-progress order available to every page, so leaving the
/// Order page and coming back keeps the choices.
class OrderScope extends InheritedNotifier<OrderController> {
  const OrderScope({
    super.key,
    required OrderController order,
    required super.child,
  }) : super(notifier: order);

  static OrderController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<OrderScope>();
    assert(scope != null, 'No OrderScope above this widget');
    return scope!.notifier!;
  }
}
