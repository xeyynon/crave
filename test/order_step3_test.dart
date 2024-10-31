import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crave/app/app.dart';
import 'package:crave/data/sample_menu.dart';
import 'package:crave/features/order/order_controller.dart';
import 'package:crave/features/order/order_screen.dart';

import 'helpers.dart';

final rockPlaza = sampleMenu.locations[0];
final swagat = rockPlaza.vendors[0];
final olive = rockPlaza.vendors[1];
final naan = swagat.items.firstWhere((i) => i.name == 'Butter Naan');

Future<void> openOrder(WidgetTester tester, {double width = 390}) async {
  useWidth(tester, width, height: 844);
  await tester.pumpWidget(const CraveApp(initialLocation: '/order'));
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key));
  await tester.scrollUntilVisible(finder, 200, scrollable: pageScroll);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> chooseHostel(WidgetTester tester, String hostel) async {
  await tap(tester, 'hostel');
  await tester.tap(find.text(hostel).last);
  await tester.pumpAndSettle();
}

void main() {
  group('OrderController checks', () {
    test('a new order lists everything that is missing, in order', () {
      final order = OrderController(menu: sampleMenu);
      expect(order.problems, [
        OrderProblem.noLocation,
        OrderProblem.noVendor,
        OrderProblem.noItems,
        OrderProblem.noHostel,
      ]);
      expect(order.isReady, isFalse);
    });

    test('a complete order has no problems', () {
      final order = OrderController(menu: sampleMenu)
        ..selectLocation(rockPlaza)
        ..selectVendor(swagat)
        ..increment(naan)
        ..selectHostel('MH 2');
      expect(order.problems, isEmpty);
      expect(order.isReady, isTrue);
    });

    test('the hostel stays when the vendor changes, the items do not', () {
      final order = OrderController(menu: sampleMenu)
        ..selectLocation(rockPlaza)
        ..selectVendor(swagat)
        ..increment(naan)
        ..selectHostel('LH 3')
        ..selectVendor(olive);
      expect(order.hostel, 'LH 3');
      expect(order.problems, [OrderProblem.noItems]);
    });

    test('an unknown hostel is refused', () {
      final order = OrderController(menu: sampleMenu);
      expect(() => order.selectHostel('MH 9'), throwsArgumentError);
      expect(order.hostel, isNull);
    });
  });

  group('order page', () {
    testWidgets('nothing is flagged before "Review order" is pressed', (
      tester,
    ) async {
      await openOrder(tester);
      expect(find.byKey(const ValueKey('order-problems')), findsNothing);
    });

    testWidgets('"Review order" on an empty order lists all four gaps', (
      tester,
    ) async {
      await openOrder(tester);
      await tap(tester, 'review-order');

      for (final p in OrderProblem.values) {
        expect(find.text(p.message), findsOneWidget);
      }
      expect(find.byKey(const ValueKey('ready-note')), findsNothing);
    });

    testWidgets('gaps disappear as they are filled, then the order is ready', (
      tester,
    ) async {
      await openOrder(tester);
      await tap(tester, 'review-order');

      await tap(tester, 'location-rock-plaza');
      await tap(tester, 'vendor-swagat');
      expect(find.text(OrderProblem.noLocation.message), findsNothing);
      expect(find.text(OrderProblem.noVendor.message), findsNothing);
      expect(find.text(OrderProblem.noItems.message), findsOneWidget);

      await tap(tester, 'plus-${naan.id}');
      expect(find.text(OrderProblem.noItems.message), findsNothing);
      expect(find.text(OrderProblem.noHostel.message), findsOneWidget);

      await chooseHostel(tester, 'MH 4');
      expect(find.byKey(const ValueKey('order-problems')), findsNothing);
      expect(find.text(OrderScreen.readyNote), findsOneWidget);
    });

    testWidgets('the order is kept after leaving the page and coming back', (
      tester,
    ) async {
      await openOrder(tester, width: 1280);
      await tap(tester, 'location-rock-plaza');
      await tap(tester, 'vendor-swagat');
      await tap(tester, 'plus-${naan.id}');
      await tap(tester, 'plus-${naan.id}');
      await chooseHostel(tester, 'LH 2');

      await tester.tap(headerLink('Home'));
      await tester.pumpAndSettle();
      expect(find.text('Deliver to'), findsNothing, reason: 'order page left');

      await tester.tap(headerLink('Order now'));
      await tester.pumpAndSettle();
      expect(find.text('Menu at Swagat'), findsOneWidget);
      expect(find.text('2 items chosen.'), findsOneWidget);
      expect(find.text('LH 2'), findsOneWidget);
    });

    for (final width in const [1280.0, 360.0]) {
      testWidgets('no layout overflow at ${width}px with all gaps listed', (
        tester,
      ) async {
        await openOrder(tester, width: width);
        await tap(tester, 'review-order');
        expect(tester.takeException(), isNull);
      });
    }
  });
}
