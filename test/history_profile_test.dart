import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crave/app/app.dart';
import 'package:crave/app/router.dart';
import 'package:crave/core/storage/local_store.dart';
import 'package:crave/data/sample_menu.dart';
import 'package:crave/features/order/history_screen.dart';
import 'package:crave/features/order/order_controller.dart';
import 'package:crave/features/order/placed_order.dart';
import 'package:crave/features/signup/profile.dart';

import 'helpers.dart';

final rockPlaza = sampleMenu.locations[0];
final swagat = rockPlaza.vendors[0];
final olive = rockPlaza.vendors[1];
final naan = swagat.items.firstWhere((i) => i.name == 'Butter Naan');
final pizza = olive.items.firstWhere((i) => i.name == 'Margherita Pizza');

/// A store holding two placed orders: Swagat (older) and Olive (newer).
Future<MemoryStore> storeWithTwoOrders() async {
  final store = MemoryStore();
  var n = 1000;
  final order = OrderController(
    menu: sampleMenu,
    store: store,
    newReference: () => 'DEMO-${n++}',
    clock: () => DateTime(2026, 12, 8, 12, 30),
  );
  order
    ..selectLocation(rockPlaza)
    ..selectVendor(swagat)
    ..increment(naan)
    ..selectHostel('MH 2')
    ..placeDemoOrder()
    ..selectLocation(rockPlaza)
    ..selectVendor(olive)
    ..increment(pizza)
    ..increment(pizza)
    ..placeDemoOrder();
  return store;
}

Future<void> open(
  WidgetTester tester,
  String path, {
  LocalStore? store,
  double width = 390,
}) async {
  useWidth(tester, width, height: 844);
  await tester.pumpWidget(CraveApp(initialLocation: path, store: store));
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key));
  await tester.scrollUntilVisible(finder, 200, scrollable: pageScroll);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('controller', () {
    test('references stay unique even when the random pick repeats', () {
      final picks = ['DEMO-1111', 'DEMO-1111', 'DEMO-1111', 'DEMO-2222'];
      var i = 0;
      final order = OrderController(
        menu: sampleMenu,
        newReference: () => picks[i++],
      );
      for (var k = 0; k < 2; k++) {
        order
          ..selectLocation(rockPlaza)
          ..selectVendor(swagat)
          ..increment(naan)
          ..selectHostel('CB')
          ..placeDemoOrder();
      }
      expect(order.history.map((p) => p.reference), ['DEMO-2222', 'DEMO-1111']);
    });

    test(
      'the tracker can move an older order without touching the newest',
      () async {
        final order = OrderController(
          menu: sampleMenu,
          store: await storeWithTwoOrders(),
        );
        order.advanceDemoDelivery(reference: 'DEMO-1000');
        expect(
          order.placedByReference('DEMO-1000')!.step,
          DeliveryStep.preparing,
        );
        expect(order.placedByReference('DEMO-1001')!.step, DeliveryStep.placed);
        expect(
          () => order.advanceDemoDelivery(reference: 'DEMO-9999'),
          throwsStateError,
        );
      },
    );

    test('clearing history keeps the order in progress', () async {
      final order =
          OrderController(menu: sampleMenu, store: await storeWithTwoOrders())
            ..selectLocation(rockPlaza)
            ..selectVendor(swagat)
            ..increment(naan);
      order.clearHistory();
      expect(order.history, isEmpty);
      expect(order.itemCount, 1);
    });
  });

  group('My orders page', () {
    testWidgets('is in the header', (tester) async {
      await open(tester, Routes.home, width: 1280);
      await tester.tap(headerLink('My orders'));
      await tester.pumpAndSettle();
      expect(find.text(HistoryScreen.keptNote), findsOneWidget);
    });

    testWidgets('with nothing placed, says so and offers to start', (
      tester,
    ) async {
      await open(tester, Routes.orders);
      expect(find.byKey(const ValueKey('history-empty')), findsOneWidget);
      expect(find.text('Start an order'), findsOneWidget);
    });

    testWidgets('lists orders newest first with total and demo status', (
      tester,
    ) async {
      await open(tester, Routes.orders, store: await storeWithTwoOrders());
      expect(find.text('2 demo orders'), findsOneWidget);

      final newer = tester.getTopLeft(find.text('Olive, Rock Plaza')).dy;
      final older = tester.getTopLeft(find.text('Swagat, Rock Plaza')).dy;
      expect(newer, lessThan(older));
      expect(find.text(r'2 items, $20.00'), findsOneWidget);
      expect(find.text(r'1 item, $4.00'), findsOneWidget);
      expect(find.text('Status (demo): Order placed'), findsNWidgets(2));
    });

    testWidgets('opening an order shows it, and its tracker moves only it', (
      tester,
    ) async {
      await open(tester, Routes.orders, store: await storeWithTwoOrders());
      await tap(tester, 'history-DEMO-1000');

      expect(find.text('Demo order DEMO-1000'), findsOneWidget);
      expect(find.text('1 × Butter Naan'), findsOneWidget);
      await tap(tester, 'next-step');
      expect(find.text('Current status: Preparing'), findsOneWidget);

      await tap(tester, 'to-my-orders');
      expect(find.text('Status (demo): Preparing'), findsOneWidget);
      expect(find.text('Status (demo): Order placed'), findsOneWidget);
    });

    testWidgets('an unknown order address says it is not here', (tester) async {
      await open(tester, '${Routes.orders}/DEMO-0000');
      expect(find.text('Order not found'), findsOneWidget);
      expect(find.text('Go to My orders'), findsOneWidget);
    });

    testWidgets('clearing asks first; "Keep my orders" keeps them', (
      tester,
    ) async {
      await open(tester, Routes.orders, store: await storeWithTwoOrders());
      await tap(tester, 'clear-history');
      expect(find.text('Clear order history?'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('clear-cancel')));
      await tester.pumpAndSettle();
      expect(find.text('2 demo orders'), findsOneWidget);
    });

    testWidgets('confirming clears them, also after a reload', (tester) async {
      final store = await storeWithTwoOrders();
      await open(tester, Routes.orders, store: store);
      await tap(tester, 'clear-history');
      await tester.tap(find.byKey(const ValueKey('clear-confirm')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('history-empty')), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await open(tester, Routes.orders, store: store);
      expect(find.byKey(const ValueKey('history-empty')), findsOneWidget);
    });

    for (final width in const [720.0, 1280.0, 360.0]) {
      testWidgets('no layout overflow at ${width}px, header included', (
        tester,
      ) async {
        await open(
          tester,
          Routes.orders,
          store: await storeWithTwoOrders(),
          width: width,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('profile on the sign-up page', () {
    const asha = SavedProfile(
      name: 'Asha Rao',
      email: 'asha@example.com',
      rollNumber: '23BCE7123',
      hostel: 'LH 2',
    );

    Future<MemoryStore> storeWithAsha() async {
      final store = MemoryStore();
      await ProfileController(store: store).save(asha);
      return store;
    }

    testWidgets('shows the saved details', (tester) async {
      await open(tester, Routes.signup, store: await storeWithAsha());
      for (final value in [
        'Asha Rao',
        'asha@example.com',
        '23BCE7123',
        'LH 2',
      ]) {
        expect(find.textContaining(value), findsWidgets, reason: value);
      }
    });

    testWidgets('editing changes the details, with no password fields', (
      tester,
    ) async {
      final store = await storeWithAsha();
      await open(tester, Routes.signup, store: store);
      await tap(tester, 'signup-edit');

      expect(find.text('Edit your details'), findsOneWidget);
      expect(find.byKey(const ValueKey('signup-password')), findsNothing);
      expect(find.byKey(const ValueKey('signup-confirm')), findsNothing);

      final email = find.byKey(const ValueKey('signup-email'));
      await tester.scrollUntilVisible(email, 200, scrollable: pageScroll);
      await tester.enterText(email, 'asha.rao@example.com');
      await tap(tester, 'signup-submit');

      expect(find.textContaining('asha.rao@example.com'), findsOneWidget);
      expect(
        ProfileController(store: store).profile!.email,
        'asha.rao@example.com',
      );
    });

    testWidgets('editing still checks the fields', (tester) async {
      await open(tester, Routes.signup, store: await storeWithAsha());
      await tap(tester, 'signup-edit');
      final name = find.byKey(const ValueKey('signup-name'));
      await tester.scrollUntilVisible(name, 200, scrollable: pageScroll);
      await tester.enterText(name, '');
      await tap(tester, 'signup-submit');
      expect(find.text('Enter your full name.'), findsOneWidget);
    });

    testWidgets('cancel leaves the details as they were', (tester) async {
      final store = await storeWithAsha();
      await open(tester, Routes.signup, store: store);
      await tap(tester, 'signup-edit');
      final name = find.byKey(const ValueKey('signup-name'));
      await tester.enterText(name, 'Someone Else');
      await tap(tester, 'signup-cancel-edit');

      expect(find.textContaining('Asha Rao'), findsWidgets);
      expect(ProfileController(store: store).profile!.name, 'Asha Rao');
    });
  });
}
