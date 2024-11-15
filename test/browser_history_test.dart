import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crave/app/app.dart';
import 'package:crave/app/router.dart';
import 'package:crave/core/storage/local_store.dart';
import 'package:crave/data/sample_menu.dart';
import 'package:crave/features/order/order_controller.dart';

import 'helpers.dart';

/// What the browser does on Back/Forward: hands the app an address plus the
/// history state go_router stored for it (copied from a real browser's
/// `history.state`, 2026-12-08).
Future<void> browserGoesTo(WidgetTester tester, String location) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    SystemChannels.navigation.name,
    SystemChannels.navigation.codec.encodeMethodCall(
      MethodCall('pushRouteInformation', {
        'location': location,
        'state': {
          'location': location,
          'state': {'codec': 'json', 'encoded': 'null'},
          'imperativeMatches': <Object>[],
        },
      }),
    ),
    (_) {},
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Back, Back, Forward between My orders and an order', (
    tester,
  ) async {
    final store = MemoryStore();
    final swagat = sampleMenu.locations[0].vendors[0];
    OrderController(
        menu: sampleMenu,
        store: store,
        newReference: () => 'DEMO-1000',
      )
      ..selectLocation(sampleMenu.locations[0])
      ..selectVendor(swagat)
      ..increment(swagat.items.first)
      ..selectHostel('MH 2')
      ..placeDemoOrder();

    useWidth(tester, 1280, height: 844);
    await tester.pumpWidget(
      CraveApp(initialLocation: Routes.orders, store: store),
    );
    await tester.pumpAndSettle();

    bool onDetail() => find.text('Demo order DEMO-1000').evaluate().isNotEmpty;

    await tester.tap(find.byKey(const ValueKey('history-DEMO-1000')));
    await tester.pumpAndSettle();
    expect(onDetail(), isTrue, reason: 'tap order');
    final back = find.byKey(const ValueKey('to-my-orders'));
    await tester.scrollUntilVisible(back, 200, scrollable: pageScroll);
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(onDetail(), isFalse, reason: 'in-app back');

    await browserGoesTo(tester, '/orders/DEMO-1000');
    expect(onDetail(), isTrue, reason: 'browser back 1');
    await browserGoesTo(tester, '/orders');
    expect(onDetail(), isFalse, reason: 'browser back 2');
    await browserGoesTo(tester, '/orders/DEMO-1000');
    expect(onDetail(), isTrue, reason: 'browser forward');
  });
}
