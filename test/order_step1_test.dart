import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crave/app/app.dart';
import 'package:crave/data/sample_menu.dart';
import 'package:crave/features/order/order_controller.dart';
import 'package:crave/features/order/order_screen.dart';

import 'helpers.dart';

final rockPlaza = sampleMenu.locations[0];
final foodStreet = sampleMenu.locations[1];

Future<void> openOrder(WidgetTester tester, {double width = 390}) async {
  useWidth(tester, width, height: 844);
  await tester.pumpWidget(const CraveApp(initialLocation: '/order'));
  await tester.pumpAndSettle();
}

Future<void> pick(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key));
  await tester.scrollUntilVisible(finder, 200);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('OrderController', () {
    test('choosing a vendor needs a food area first', () {
      final order = OrderController(menu: sampleMenu);
      expect(
        () => order.selectVendor(rockPlaza.vendors.first),
        throwsArgumentError,
      );
    });

    test('a vendor from another food area is refused', () {
      final order = OrderController(menu: sampleMenu)
        ..selectLocation(rockPlaza);
      expect(
        () => order.selectVendor(foodStreet.vendors.first),
        throwsArgumentError,
      );
      expect(order.vendor, isNull);
    });

    test('changing food area clears the vendor', () {
      final order = OrderController(menu: sampleMenu)
        ..selectLocation(rockPlaza)
        ..selectVendor(rockPlaza.vendors.first);
      expect(order.vendor, rockPlaza.vendors.first);

      order.selectLocation(foodStreet);
      expect(order.location, foodStreet);
      expect(order.vendor, isNull);
    });

    test('choosing the same food area again keeps the vendor', () {
      final order = OrderController(menu: sampleMenu)
        ..selectLocation(rockPlaza)
        ..selectVendor(rockPlaza.vendors.first)
        ..selectLocation(rockPlaza);
      expect(order.vendor, rockPlaza.vendors.first);
    });
  });

  group('order page', () {
    testWidgets('says the menu and prices are samples', (tester) async {
      await openOrder(tester);
      expect(find.text(OrderScreen.sampleNote), findsOneWidget);
    });

    testWidgets('lists every food area and no vendors until one is picked', (
      tester,
    ) async {
      await openOrder(tester);
      for (final l in sampleMenu.locations) {
        expect(find.byKey(ValueKey('location-${l.id}')), findsOneWidget);
      }
      expect(find.textContaining('Vendor at'), findsNothing);
    });

    testWidgets('picking Food Street shows only its 5 vendors', (tester) async {
      await openOrder(tester);
      await pick(tester, 'location-food-street');

      expect(find.text('Vendor at Food Street'), findsOneWidget);
      for (final v in foodStreet.vendors) {
        expect(find.byKey(ValueKey('vendor-${v.id}')), findsOneWidget);
      }
      for (final v in rockPlaza.vendors) {
        expect(find.byKey(ValueKey('vendor-${v.id}')), findsNothing);
      }
    });

    testWidgets('switching food area replaces the vendor list', (tester) async {
      await openOrder(tester);
      await pick(tester, 'location-rock-plaza');
      await pick(tester, 'vendor-swagat');
      expect(find.textContaining('Choosing items from Swagat'), findsOneWidget);

      await pick(tester, 'location-food-street');
      expect(find.byKey(const ValueKey('vendor-swagat')), findsNothing);
      expect(find.textContaining('Choosing items from'), findsNothing);
    });

    for (final width in const [1280.0, 360.0]) {
      testWidgets('no layout overflow at ${width}px', (tester) async {
        await openOrder(tester, width: width);
        await pick(tester, 'location-food-street');
        await pick(tester, 'vendor-ice-cream-bakery');
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('keyboard only: Tab to a food area, Space chooses it', (
      tester,
    ) async {
      await openOrder(tester, width: 1280);
      final rock = find.byKey(const ValueKey('location-rock-plaza'));

      // True when keyboard focus is anywhere inside the Rock Plaza row.
      bool rockFocused() {
        final focused = FocusManager.instance.primaryFocus?.context;
        if (focused == null) return false;
        final row = tester.element(rock);
        var inside = identical(focused, row);
        focused.visitAncestorElements((e) {
          if (identical(e, row)) inside = true;
          return !inside;
        });
        return inside;
      }

      for (var i = 0; i < 12 && !rockFocused(); i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
      }
      expect(rockFocused(), isTrue, reason: 'Tab should reach Rock Plaza');

      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(find.text('Vendor at Rock Plaza'), findsOneWidget);
    });
  });
}
