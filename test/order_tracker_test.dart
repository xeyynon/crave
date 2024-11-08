import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crave/app/app.dart';
import 'package:crave/app/router.dart';
import 'package:crave/data/sample_menu.dart';
import 'package:crave/features/order/demo_tracker.dart';
import 'package:crave/features/order/order_controller.dart';
import 'package:crave/features/order/placed_order.dart';

import 'helpers.dart';

final rockPlaza = sampleMenu.locations[0];
final swagat = rockPlaza.vendors[0];
final naan = swagat.items.firstWhere((i) => i.name == 'Butter Naan');

OrderController placedOrder() => OrderController(menu: sampleMenu)
  ..selectLocation(rockPlaza)
  ..selectVendor(swagat)
  ..increment(naan)
  ..selectHostel('LH 1')
  ..placeDemoOrder();

Future<void> tap(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key));
  await tester.scrollUntilVisible(finder, 200, scrollable: pageScroll);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> openConfirmation(WidgetTester tester, {double width = 390}) async {
  useWidth(tester, width, height: 844);
  await tester.pumpWidget(const CraveApp(initialLocation: Routes.order));
  await tester.pumpAndSettle();
  await tap(tester, 'location-rock-plaza');
  await tap(tester, 'vendor-swagat');
  await tap(tester, 'plus-${naan.id}');
  await tap(tester, 'hostel');
  await tester.tap(find.text('LH 1').last);
  await tester.pumpAndSettle();
  await tap(tester, 'review-order');
  await tap(tester, 'place-order');
  await tester.scrollUntilVisible(
    find.byKey(const ValueKey('demo-tracker')),
    200,
    scrollable: pageScroll,
  );
}

String wordFor(WidgetTester tester, DeliveryStep step) =>
    tester.widget<Text>(find.byKey(ValueKey('step-word-${step.name}'))).data!;

void main() {
  group('demo delivery steps', () {
    test('a new order starts at "Order placed"', () {
      expect(placedOrder().lastPlaced!.step, DeliveryStep.placed);
    });

    test('moves one step per call and stops at "Delivered"', () {
      final order = placedOrder();
      final seen = <DeliveryStep>[];
      for (var i = 0; i < 6; i++) {
        order.advanceDemoDelivery();
        seen.add(order.lastPlaced!.step);
      }
      expect(seen, [
        DeliveryStep.preparing,
        DeliveryStep.outForDelivery,
        DeliveryStep.delivered,
        DeliveryStep.delivered,
        DeliveryStep.delivered,
        DeliveryStep.delivered,
      ]);
    });

    test('moving the step keeps everything else about the order', () {
      final order = placedOrder();
      final before = order.lastPlaced!;
      order.advanceDemoDelivery();
      final after = order.lastPlaced!;
      expect(after.reference, before.reference);
      expect(after.total, before.total);
      expect(after.lines, before.lines);
    });

    test('there is nothing to move before an order is placed', () {
      expect(
        OrderController(menu: sampleMenu).advanceDemoDelivery,
        throwsStateError,
      );
    });

    test('a new order starts again at "Order placed"', () {
      final order = placedOrder()
        ..advanceDemoDelivery()
        ..advanceDemoDelivery()
        ..selectLocation(rockPlaza)
        ..selectVendor(swagat)
        ..increment(naan)
        ..placeDemoOrder();
      expect(order.lastPlaced!.step, DeliveryStep.placed);
    });
  });

  group('tracker on the confirmation page', () {
    testWidgets('starts with "Order placed" now and says it is a demo', (
      tester,
    ) async {
      await openConfirmation(tester);
      expect(find.text(DemoTracker.note), findsOneWidget);
      expect(find.text('Current status: Order placed'), findsOneWidget);
      expect(wordFor(tester, DeliveryStep.placed), 'Now');
      expect(wordFor(tester, DeliveryStep.preparing), 'Next');
      expect(wordFor(tester, DeliveryStep.delivered), 'Next');
    });

    testWidgets('each press moves one step; at Delivered the button stops', (
      tester,
    ) async {
      await openConfirmation(tester);

      await tap(tester, 'next-step');
      expect(find.text('Current status: Preparing'), findsOneWidget);
      expect(wordFor(tester, DeliveryStep.placed), 'Done');
      expect(wordFor(tester, DeliveryStep.preparing), 'Now');

      await tap(tester, 'next-step');
      await tap(tester, 'next-step');
      expect(find.text('Current status: Delivered'), findsOneWidget);
      for (final step in DeliveryStep.values) {
        expect(wordFor(tester, step), 'Done', reason: step.label);
      }
      final next = find.byKey(const ValueKey('next-step'));
      expect(tester.widget<OutlinedButton>(next).onPressed, isNull);
      expect(find.text(DemoTracker.finished), findsOneWidget);
    });

    testWidgets('nothing moves on its own, even after an hour', (tester) async {
      await openConfirmation(tester);
      await tester.pump(const Duration(hours: 1));
      expect(find.text('Current status: Order placed'), findsOneWidget);
    });

    testWidgets('screen readers hear each step with its word', (tester) async {
      await openConfirmation(tester);
      final handle = tester.ensureSemantics();
      expect(find.bySemanticsLabel('Order placed: Now'), findsOneWidget);
      expect(find.bySemanticsLabel('Delivered: Next'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('the step is kept after leaving and coming back', (
      tester,
    ) async {
      await openConfirmation(tester, width: 1280);
      await tap(tester, 'next-step');
      await tester.tap(headerLink('Home'));
      await tester.pumpAndSettle();
      GoRouterHelper.go(tester, Routes.orderPlaced);
      await tester.pumpAndSettle();
      expect(find.text('Current status: Preparing'), findsOneWidget);
    });

    for (final width in const [1280.0, 360.0]) {
      testWidgets('no layout overflow at ${width}px', (tester) async {
        await openConfirmation(tester, width: width);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
