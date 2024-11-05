import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:crave/app/app.dart';
import 'package:crave/app/router.dart';
import 'package:crave/data/sample_menu.dart';
import 'package:crave/features/order/order_controller.dart';
import 'package:crave/features/order/placed_screen.dart';

import 'helpers.dart';

final rockPlaza = sampleMenu.locations[0];
final swagat = rockPlaza.vendors[0];
final naan = swagat.items.firstWhere((i) => i.name == 'Butter Naan'); // $2.00
final dal = swagat.items.firstWhere((i) => i.name == 'Dal Makhani'); // $7.50

OrderController readyOrder({String reference = 'DEMO-1234'}) =>
    OrderController(
        menu: sampleMenu,
        newReference: () => reference,
        clock: () => DateTime(2026, 12, 7, 14, 32),
      )
      ..selectLocation(rockPlaza)
      ..selectVendor(swagat)
      ..increment(naan)
      ..increment(naan)
      ..increment(dal)
      ..setNote(naan, 'extra butter')
      ..selectHostel('MH 3');

Future<void> tap(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key));
  await tester.scrollUntilVisible(finder, 200, scrollable: pageScroll);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> placeSampleOrder(WidgetTester tester, {double width = 390}) async {
  useWidth(tester, width, height: 844);
  await tester.pumpWidget(const CraveApp(initialLocation: Routes.order));
  await tester.pumpAndSettle();
  await tap(tester, 'location-rock-plaza');
  await tap(tester, 'vendor-swagat');
  await tap(tester, 'plus-${naan.id}');
  await tap(tester, 'plus-${naan.id}');
  await tap(tester, 'plus-${dal.id}');
  await tap(tester, 'hostel');
  await tester.tap(find.text('MH 3').last);
  await tester.pumpAndSettle();
  await tap(tester, 'review-order');
  await tap(tester, 'place-order');
}

void main() {
  group('placing a demo order', () {
    test('records a snapshot with the reference, time and totals', () {
      final order = readyOrder();
      final placed = order.placeDemoOrder();

      expect(placed.reference, 'DEMO-1234');
      expect(placed.placedAt, DateTime(2026, 12, 7, 14, 32));
      expect(placed.vendorName, 'Swagat');
      expect(placed.locationName, 'Rock Plaza');
      expect(placed.hostel, 'MH 3');
      expect(placed.itemCount, 3);
      expect(
        placed.lines.firstWhere((l) => l.item == naan).note,
        'extra butter',
      );
      expect(placed.subtotal.format(), r'$11.50');
      expect(placed.total.format(), r'$13.50');
      expect(order.lastPlaced, same(placed));
    });

    test('then starts a fresh order but keeps the hostel', () {
      final order = readyOrder()..placeDemoOrder();
      expect(order.location, isNull);
      expect(order.vendor, isNull);
      expect(order.itemCount, 0);
      expect(order.hostel, 'MH 3');
    });

    test('the snapshot does not change when the next order is built', () {
      final order = readyOrder();
      final placed = order.placeDemoOrder();
      order
        ..selectLocation(rockPlaza)
        ..selectVendor(swagat)
        ..increment(dal);
      expect(placed.itemCount, 3);
      expect(placed.total.format(), r'$13.50');
    });

    test('an incomplete order cannot be placed', () {
      final order = OrderController(menu: sampleMenu);
      expect(order.placeDemoOrder, throwsStateError);
      expect(order.lastPlaced, isNull);
    });

    test('references read DEMO- and four digits', () {
      final random = Random(1);
      for (var i = 0; i < 200; i++) {
        expect(randomDemoReference(random), matches(RegExp(r'^DEMO-\d{4}$')));
      }
    });
  });

  group('confirmation page', () {
    testWidgets('says it was a demo and shows the reference and order', (
      tester,
    ) async {
      await placeSampleOrder(tester);

      expect(find.text('Demo order placed'), findsOneWidget);
      expect(find.text(PlacedScreen.demoNote), findsOneWidget);
      expect(find.textContaining(RegExp(r'DEMO-\d{4}')), findsOneWidget);
      expect(find.textContaining('Swagat, Rock Plaza'), findsOneWidget);
      expect(find.textContaining('MH 3'), findsOneWidget);
      expect(find.text('2 × Butter Naan'), findsOneWidget);
      expect(find.text('1 × Dal Makhani'), findsOneWidget);
      expect(
        find.textContaining('minutes'),
        findsNothing,
        reason: 'no made-up delivery time',
      );
    });

    testWidgets('"Start a new order" opens an empty order, hostel kept', (
      tester,
    ) async {
      await placeSampleOrder(tester);
      await tap(tester, 'new-order');

      expect(find.text('Food area'), findsOneWidget);
      expect(find.text('Menu at Swagat'), findsNothing);
      expect(find.text('MH 3'), findsOneWidget);
    });

    testWidgets('browser Back from the confirmation does not re-place it', (
      tester,
    ) async {
      await placeSampleOrder(tester);
      // The review address now holds an empty order, so it can't be placed
      // a second time.
      GoRouter.of(tester.element(find.byType(Scaffold).first))
          .go(Routes.orderReview);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('review-not-ready')), findsOneWidget);
      expect(find.byKey(const ValueKey('place-order')), findsNothing);
    });

    testWidgets('opening the address before any order says so', (tester) async {
      useWidth(tester, 390, height: 844);
      await tester.pumpWidget(
        const CraveApp(initialLocation: Routes.orderPlaced),
      );
      await tester.pumpAndSettle();
      expect(find.text('No order placed yet'), findsOneWidget);
      expect(find.textContaining('DEMO-'), findsNothing);
    });

    for (final width in const [1280.0, 360.0]) {
      testWidgets('no layout overflow at ${width}px', (tester) async {
        await placeSampleOrder(tester, width: width);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
