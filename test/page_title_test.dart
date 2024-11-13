import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crave/app/app.dart';
import 'package:crave/app/router.dart';
import 'package:crave/core/storage/local_store.dart';
import 'package:crave/data/sample_menu.dart';
import 'package:crave/features/order/order_controller.dart';

import 'helpers.dart';

/// The browser tab title currently set (the deepest Title widget wins).
String tabTitle(WidgetTester tester) =>
    tester.widgetList<Title>(find.byType(Title)).last.title;

void main() {
  test('every page address has a title', () {
    expect(pageTitle('/'), 'Crave');
    expect(pageTitle('/order'), 'Order - Crave');
    expect(pageTitle('/order/review'), 'Review order - Crave');
    expect(pageTitle('/order/placed'), 'Order placed - Crave');
    expect(pageTitle('/orders'), 'My orders - Crave');
    expect(pageTitle('/orders/DEMO-1234'), 'DEMO-1234 - Crave');
    expect(pageTitle('/signup'), 'Sign up - Crave');
    expect(pageTitle('/survey'), 'Survey results - Crave');
    expect(pageTitle('/orders/'), 'Page not found - Crave');
    expect(pageTitle(null), 'Page not found - Crave');
  });

  testWidgets('going back to a page that was open underneath updates the tab '
      'title', (tester) async {
    // The bug: /orders/DEMO-1000 -> back to /orders kept "DEMO-1000 - Crave".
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

    useWidth(tester, 390, height: 844);
    await tester.pumpWidget(
      CraveApp(initialLocation: Routes.orders, store: store),
    );
    await tester.pumpAndSettle();
    expect(tabTitle(tester), 'My orders - Crave');

    Nav.go(tester, '${Routes.orders}/DEMO-1000');
    await tester.pumpAndSettle();
    expect(tabTitle(tester), 'DEMO-1000 - Crave');

    Nav.go(tester, Routes.orders);
    await tester.pumpAndSettle();
    expect(tabTitle(tester), 'My orders - Crave');
  });

  testWidgets('browser Back (a pop) to the page underneath updates the title '
      'and the header', (tester) async {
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
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .push('${Routes.orders}/DEMO-1000');
    await tester.pumpAndSettle();
    expect(tabTitle(tester), 'DEMO-1000 - Crave');

    GoRouter.of(tester.element(find.byType(Scaffold).first)).pop();
    await tester.pumpAndSettle();
    expect(tabTitle(tester), 'My orders - Crave');
  });

  testWidgets('browser Back really changes the tab title the browser shows', (
    tester,
  ) async {
    // Record what Flutter actually tells the browser, not just widget state.
    final sentTitles = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemChrome.setApplicationSwitcherDescription') {
          sentTitles.add((call.arguments as Map)['label'] as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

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
    await tester.tap(find.byKey(const ValueKey('history-DEMO-1000')));
    await tester.pumpAndSettle();
    expect(sentTitles.last, 'DEMO-1000 - Crave');

    // The browser's Back button arrives as a new address from outside.
    await browserGoesTo(tester, Routes.orders);
    expect(sentTitles.last, 'My orders - Crave');
    expect(find.text('My orders'), findsWidgets);
  });

  testWidgets('review -> back to the order page updates the title too', (
    tester,
  ) async {
    useWidth(tester, 390, height: 844);
    await tester.pumpWidget(
      const CraveApp(initialLocation: Routes.orderReview),
    );
    await tester.pumpAndSettle();
    expect(tabTitle(tester), 'Review order - Crave');
    Nav.go(tester, Routes.order);
    await tester.pumpAndSettle();
    expect(tabTitle(tester), 'Order - Crave');
  });
}

/// What the browser does on Back/Forward: hands the app a new address.
Future<void> browserGoesTo(WidgetTester tester, String location) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    SystemChannels.navigation.name,
    SystemChannels.navigation.codec.encodeMethodCall(
      MethodCall('pushRouteInformation', {'location': location, 'state': null}),
    ),
    (_) {},
  );
  await tester.pumpAndSettle();
}
