import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crave/app/app.dart';
import 'package:crave/app/router.dart';
import 'package:crave/data/sample_menu.dart';
import 'package:crave/features/order/order_controller.dart';
import 'package:crave/features/order/review_screen.dart';

import 'helpers.dart';

final rockPlaza = sampleMenu.locations[0];
final swagat = rockPlaza.vendors[0];
final naan = swagat.items.firstWhere((i) => i.name == 'Butter Naan'); // $2.00
final dal = swagat.items.firstWhere((i) => i.name == 'Dal Makhani'); // $7.50

Future<void> tap(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key));
  await tester.scrollUntilVisible(finder, 200, scrollable: pageScroll);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Builds 2 Butter Naan (with a note) + 1 Dal Makhani to MH 3, then opens
/// the review page.
Future<void> reviewSampleOrder(
  WidgetTester tester, {
  double width = 390,
}) async {
  useWidth(tester, width, height: 844);
  await tester.pumpWidget(const CraveApp(initialLocation: Routes.order));
  await tester.pumpAndSettle();
  await tap(tester, 'location-rock-plaza');
  await tap(tester, 'vendor-swagat');
  await tap(tester, 'plus-${naan.id}');
  await tap(tester, 'plus-${naan.id}');
  await tap(tester, 'plus-${dal.id}');
  final note = find.byKey(ValueKey('note-${naan.id}'));
  await tester.scrollUntilVisible(note, 200, scrollable: pageScroll);
  await tester.enterText(note, 'extra butter');
  await tap(tester, 'hostel');
  await tester.tap(find.text('MH 3').last);
  await tester.pumpAndSettle();
  await tap(tester, 'review-order');
}

String moneyIn(WidgetTester tester, String key) => tester
    .widgetList<Text>(
      find.descendant(
        of: find.byKey(ValueKey(key)),
        matching: find.byType(Text),
      ),
    )
    .last
    .data!;

void main() {
  group('OrderController totals', () {
    test('lines, subtotal, delivery fee and total add up exactly', () {
      final order = OrderController(menu: sampleMenu)
        ..selectLocation(rockPlaza)
        ..selectVendor(swagat)
        ..increment(dal)
        ..increment(naan)
        ..increment(naan);

      // Lines follow the menu order (Dal Makhani is listed before Naan).
      expect(order.lines.map((l) => '${l.quantity} ${l.item.name}'), [
        '1 Dal Makhani',
        '2 Butter Naan',
      ]);
      expect(order.lines[1].total.format(), r'$4.00');
      expect(order.subtotal.format(), r'$11.50');
      expect(order.deliveryFee.format(), r'$2.00');
      expect(order.total.format(), r'$13.50');
    });

    test('an empty order costs nothing, not just the delivery fee', () {
      final order = OrderController(menu: sampleMenu);
      expect(order.lines, isEmpty);
      expect(order.total.format(), r'$0.00');
    });

    test('ten of the dearest dessert still adds up exactly', () {
      final cakeStories = sampleMenu.locations[1].vendors.firstWhere(
        (v) => v.name == 'Cake Stories',
      );
      final redVelvet = cakeStories.items.firstWhere(
        (i) => i.name == 'Red Velvet Cake Slice',
      );
      final order = OrderController(menu: sampleMenu)
        ..selectLocation(sampleMenu.locations[1])
        ..selectVendor(cakeStories);
      for (var i = 0; i < OrderController.maxPerItem; i++) {
        order.increment(redVelvet);
      }
      expect(order.subtotal.format(), r'$40.00');
      expect(order.total.format(), r'$42.00');
    });
  });

  group('review page', () {
    testWidgets('shows where from, where to, each line and the totals', (
      tester,
    ) async {
      await reviewSampleOrder(tester);

      expect(find.text('Review your order'), findsOneWidget);
      expect(find.text(ReviewScreen.sampleNote), findsOneWidget);
      expect(find.textContaining('Swagat, Rock Plaza'), findsOneWidget);
      expect(find.textContaining('MH 3'), findsOneWidget);

      expect(find.text('2 × Butter Naan'), findsOneWidget);
      expect(find.text(r'$2.00 each'), findsOneWidget);
      expect(find.text('Instructions: extra butter'), findsOneWidget);
      expect(find.text('1 × Dal Makhani'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('total')),
        200,
        scrollable: pageScroll,
      );
      expect(moneyIn(tester, 'subtotal'), r'$11.50');
      expect(moneyIn(tester, 'delivery-fee'), r'$2.00');
      expect(moneyIn(tester, 'total'), r'$13.50');
    });

    testWidgets('says up front that placing is a demo', (tester) async {
      await reviewSampleOrder(tester);
      final place = find.byKey(const ValueKey('place-order'));
      await tester.scrollUntilVisible(place, 200, scrollable: pageScroll);
      expect(tester.widget<FilledButton>(place).onPressed, isNotNull);
      expect(find.text(ReviewScreen.placeNote), findsOneWidget);
    });

    testWidgets('"Change order" goes back with everything kept', (
      tester,
    ) async {
      await reviewSampleOrder(tester);
      await tap(tester, 'change-order');

      expect(find.text('Menu at Swagat'), findsOneWidget);
      expect(find.text('3 items chosen.'), findsOneWidget);
      expect(find.text('extra butter'), findsOneWidget);
    });

    testWidgets('opening the review address with an incomplete order says '
        'what is missing', (tester) async {
      useWidth(tester, 390, height: 844);
      await tester.pumpWidget(
        const CraveApp(initialLocation: Routes.orderReview),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('review-not-ready')), findsOneWidget);
      expect(find.text('• ${OrderProblem.noItems.message}'), findsOneWidget);
      expect(find.byKey(const ValueKey('total')), findsNothing);

      await tester.tap(find.text('Back to your order'));
      await tester.pumpAndSettle();
      expect(find.text('Food area'), findsOneWidget);
    });

    testWidgets('"Order now" stays marked in the header on the review page', (
      tester,
    ) async {
      useWidth(tester, 1280, height: 844);
      await tester.pumpWidget(
        const CraveApp(initialLocation: Routes.orderReview),
      );
      await tester.pumpAndSettle();
      final handle = tester.ensureSemantics();
      expect(
        tester.getSemantics(
          find
              .ancestor(
                of: headerLink('Order now'),
                matching: find.byType(Semantics),
              )
              .first,
        ),
        isSemantics(isSelected: true),
      );
      handle.dispose();
    });

    for (final width in const [1280.0, 360.0]) {
      testWidgets('no layout overflow at ${width}px', (tester) async {
        await reviewSampleOrder(tester, width: width);
        expect(tester.takeException(), isNull);
      });
    }

    test('header marking: Home only on /, others on their sub-pages', () {
      expect(isCurrentSection(Routes.home, '/'), isTrue);
      expect(isCurrentSection(Routes.home, '/order'), isFalse);
      expect(isCurrentSection(Routes.order, '/order/review'), isTrue);
      expect(isCurrentSection(Routes.order, '/orders'), isFalse);
      expect(isCurrentSection(Routes.order, null), isFalse);
    });
  });
}
