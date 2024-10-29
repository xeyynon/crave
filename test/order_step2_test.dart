import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crave/app/app.dart';
import 'package:crave/data/sample_menu.dart';
import 'package:crave/features/order/order_controller.dart';

import 'helpers.dart';

final rockPlaza = sampleMenu.locations[0];
final swagat = rockPlaza.vendors[0];
final olive = rockPlaza.vendors[1];
final naan = swagat.items.firstWhere((i) => i.name == 'Butter Naan');
final dal = swagat.items.firstWhere((i) => i.name == 'Dal Makhani');

OrderController atSwagat() => OrderController(menu: sampleMenu)
  ..selectLocation(rockPlaza)
  ..selectVendor(swagat);

Future<void> openSwagat(WidgetTester tester, {double width = 390}) async {
  useWidth(tester, width, height: 844);
  await tester.pumpWidget(const CraveApp(initialLocation: '/order'));
  await tester.pumpAndSettle();
  await tap(tester, 'location-rock-plaza');
  await tap(tester, 'vendor-swagat');
}

Future<void> tap(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key));
  await tester.scrollUntilVisible(finder, 200, scrollable: pageScroll);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

String qty(WidgetTester tester, String itemId) =>
    tester.widget<Text>(find.byKey(ValueKey('qty-$itemId'))).data!;

void main() {
  group('OrderController items', () {
    test('adds and removes, never below zero', () {
      final order = atSwagat()
        ..increment(naan)
        ..increment(naan)
        ..increment(dal);
      expect(order.quantityOf(naan), 2);
      expect(order.itemCount, 3);

      order
        ..decrement(naan)
        ..decrement(naan)
        ..decrement(naan);
      expect(order.quantityOf(naan), 0);
      expect(order.itemCount, 1);
    });

    test('stops at the per-item maximum', () {
      final order = atSwagat();
      for (var i = 0; i < OrderController.maxPerItem + 5; i++) {
        order.increment(naan);
      }
      expect(order.quantityOf(naan), OrderController.maxPerItem);
    });

    test('an item from another vendor is refused', () {
      final order = atSwagat();
      expect(() => order.increment(olive.items.first), throwsArgumentError);
      expect(order.itemCount, 0);
    });

    test('changing vendor or food area empties the order', () {
      final order = atSwagat()..increment(naan);
      order.selectVendor(olive);
      expect(order.itemCount, 0);

      order
        ..selectVendor(swagat)
        ..increment(naan)
        ..selectLocation(sampleMenu.locations[1]);
      expect(order.itemCount, 0);
    });

    test('notes: only for items in the order, cut to the limit, '
        'dropped at zero', () {
      final order = atSwagat();
      expect(() => order.setNote(naan, 'extra butter'), throwsStateError);

      order
        ..increment(naan)
        ..setNote(naan, 'x' * (OrderController.maxNoteLength + 30));
      expect(order.noteOf(naan).length, OrderController.maxNoteLength);

      order.setNote(naan, '   ');
      expect(order.noteOf(naan), '', reason: 'blank notes are not kept');

      order
        ..setNote(naan, 'extra butter')
        ..decrement(naan);
      expect(order.noteOf(naan), '');
    });
  });

  group('menu on the order page', () {
    testWidgets('lists every Swagat item with its price, starting at 0', (
      tester,
    ) async {
      await openSwagat(tester);
      expect(find.text('Menu at Swagat'), findsOneWidget);
      for (final item in swagat.items) {
        final row = find.byKey(ValueKey('item-${item.id}'));
        await tester.scrollUntilVisible(row, 200, scrollable: pageScroll);
        expect(
          find.descendant(of: row, matching: find.text(item.price.format())),
          findsOneWidget,
        );
        expect(qty(tester, item.id), '0');
      }
      expect(find.text('No items chosen yet.'), findsOneWidget);
    });

    testWidgets('+ and - change the quantity and the count', (tester) async {
      await openSwagat(tester);
      await tap(tester, 'plus-${naan.id}');
      await tap(tester, 'plus-${naan.id}');
      await tap(tester, 'plus-${dal.id}');
      expect(qty(tester, naan.id), '2');
      expect(find.text('3 items chosen.'), findsOneWidget);

      await tap(tester, 'minus-${naan.id}');
      expect(qty(tester, naan.id), '1');
      expect(find.text('2 items chosen.'), findsOneWidget);
    });

    testWidgets('- is off at 0 and + is off at the maximum', (tester) async {
      await openSwagat(tester);
      IconButton button(String key) =>
          tester.widget<IconButton>(find.byKey(ValueKey(key)));

      expect(button('minus-${naan.id}').onPressed, isNull);
      for (var i = 0; i < OrderController.maxPerItem; i++) {
        await tap(tester, 'plus-${naan.id}');
      }
      expect(qty(tester, naan.id), '${OrderController.maxPerItem}');
      expect(button('plus-${naan.id}').onPressed, isNull);
      expect(button('minus-${naan.id}').onPressed, isNotNull);
    });

    testWidgets('instructions box appears once an item is added, and goes '
        'away at 0', (tester) async {
      await openSwagat(tester);
      final note = find.byKey(ValueKey('note-${naan.id}'));
      expect(note, findsNothing);

      await tap(tester, 'plus-${naan.id}');
      await tester.scrollUntilVisible(note, 200, scrollable: pageScroll);
      await tester.enterText(note, 'extra butter');
      await tester.pumpAndSettle();
      expect(find.text('extra butter'), findsOneWidget);

      await tap(tester, 'minus-${naan.id}');
      expect(note, findsNothing);
    });

    testWidgets('choosing another vendor empties the order', (tester) async {
      await openSwagat(tester);
      await tap(tester, 'plus-${naan.id}');
      expect(find.text('1 item chosen.'), findsOneWidget);

      await tap(tester, 'vendor-olive');
      expect(find.text('Menu at Olive'), findsOneWidget);
      expect(find.text('No items chosen yet.'), findsOneWidget);
    });

    for (final width in const [1280.0, 360.0]) {
      testWidgets('no layout overflow at ${width}px with long item names', (
        tester,
      ) async {
        useWidth(tester, width, height: 844);
        await tester.pumpWidget(const CraveApp(initialLocation: '/order'));
        await tester.pumpAndSettle();
        await tap(tester, 'location-food-street');
        await tap(tester, 'vendor-cake-stories');
        await tap(tester, 'plus-cake-red-velvet-slice');
        expect(tester.takeException(), isNull);
      });
    }
  });
}
