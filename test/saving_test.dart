import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crave/app/app.dart';
import 'package:crave/app/router.dart';
import 'package:crave/core/storage/local_store.dart';
import 'package:crave/data/sample_menu.dart';
import 'package:crave/features/order/order_controller.dart';
import 'package:crave/features/order/placed_order.dart';
import 'package:crave/features/signup/profile.dart';

import 'helpers.dart';

final rockPlaza = sampleMenu.locations[0];
final swagat = rockPlaza.vendors[0];
final naan = swagat.items.firstWhere((i) => i.name == 'Butter Naan');
final dal = swagat.items.firstWhere((i) => i.name == 'Dal Makhani');

int _refs = 1000;

OrderController orderWith(LocalStore store) => OrderController(
  menu: sampleMenu,
  store: store,
  newReference: () => 'DEMO-${_refs++}',
  clock: () => DateTime(2026, 12, 8, 13, 5),
);

/// Saving happens without waiting; let it finish.
Future<void> settle() => Future<void>.delayed(Duration.zero);

Future<void> tap(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key));
  await tester.scrollUntilVisible(finder, 200, scrollable: pageScroll);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Starts the app at [path] on [store], as a page reload would.
Future<void> reload(WidgetTester tester, LocalStore store, String path) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(CraveApp(store: store, initialLocation: path));
  await tester.pumpAndSettle();
}

void main() {
  group('order saving', () {
    test('the order in progress comes back after a reload', () async {
      final store = MemoryStore();
      orderWith(store)
        ..selectLocation(rockPlaza)
        ..selectVendor(swagat)
        ..increment(naan)
        ..increment(naan)
        ..setNote(naan, 'extra butter')
        ..selectHostel('MH 4');
      await settle();

      final again = orderWith(store);
      expect(again.location, same(rockPlaza));
      expect(again.vendor, same(swagat));
      expect(again.quantityOf(naan), 2);
      expect(again.noteOf(naan), 'extra butter');
      expect(again.hostel, 'MH 4');
    });

    test('placed orders and their demo step come back, newest first', () async {
      final store = MemoryStore();
      final order = orderWith(store);
      for (final item in [naan, dal]) {
        order
          ..selectLocation(rockPlaza)
          ..selectVendor(swagat)
          ..increment(item)
          ..selectHostel('LH 1')
          ..placeDemoOrder();
      }
      order.advanceDemoDelivery();
      await settle();

      final again = orderWith(store);
      expect(again.history, hasLength(2));
      expect(again.lastPlaced!.lines.single.item.name, 'Dal Makhani');
      expect(again.lastPlaced!.step, DeliveryStep.preparing);
      expect(again.history[1].lines.single.item.name, 'Butter Naan');
      expect(again.lastPlaced!.total.format(), r'$9.50');
      expect(again.lastPlaced!.placedAt, DateTime(2026, 12, 8, 13, 5));
    });

    test(
      'only the latest ${OrderController.historyLimit} orders are kept',
      () async {
        final store = MemoryStore();
        final order = orderWith(store);
        for (var i = 0; i < OrderController.historyLimit + 5; i++) {
          order
            ..selectLocation(rockPlaza)
            ..selectVendor(swagat)
            ..increment(naan)
            ..selectHostel('CB')
            ..placeDemoOrder();
        }
        await settle();
        expect(order.history, hasLength(OrderController.historyLimit));
        expect(
          orderWith(store).history,
          hasLength(OrderController.historyLimit),
        );
      },
    );

    test('broken saved data is ignored and the app still opens', () {
      for (final junk in [
        'not json',
        '[]',
        '{"draft": 5}',
        '{"history": [{}]}',
      ]) {
        final order = orderWith(MemoryStore({StoreKeys.order: junk}));
        expect(order.history, isEmpty, reason: junk);
        expect(order.location, isNull, reason: junk);
      }
    });

    test('items no longer on the menu are dropped from a saved order', () {
      final saved = jsonEncode({
        'draft': {
          'locationId': 'rock-plaza',
          'vendorId': 'swagat',
          'hostel': 'MH 9',
          'quantities': {'gone-item': 3, naan.id: 99, dal.id: 0},
          'notes': {'gone-item': 'x'},
        },
        'history': [],
      });
      final order = orderWith(MemoryStore({StoreKeys.order: saved}));
      expect(order.vendor, same(swagat));
      expect(
        order.itemCount,
        OrderController.maxPerItem,
        reason: 'naan capped at the maximum, the rest dropped',
      );
      expect(order.hostel, isNull, reason: 'unknown hostel dropped');
    });

    test('a food area that no longer exists starts a fresh order', () {
      final saved = jsonEncode({
        'draft': {
          'locationId': 'old-canteen',
          'vendorId': 'x',
          'hostel': 'LH 2',
        },
        'history': [],
      });
      final order = orderWith(MemoryStore({StoreKeys.order: saved}));
      expect(order.location, isNull);
      expect(order.hostel, 'LH 2', reason: 'the hostel is still valid');
    });
  });

  group('profile saving', () {
    const asha = SavedProfile(
      name: 'Asha Rao',
      email: 'asha@example.com',
      rollNumber: '23BCE7123',
      hostel: 'LH 2',
    );

    test('saved details come back; removing them clears the store', () async {
      final store = MemoryStore();
      await ProfileController(store: store).save(asha);
      final again = ProfileController(store: store);
      expect(again.profile!.name, 'Asha Rao');
      expect(again.profile!.hostel, 'LH 2');

      await again.forget();
      expect(store.read(StoreKeys.profile), isNull);
      expect(ProfileController(store: store).profile, isNull);
    });

    test('broken saved details are ignored', () {
      for (final junk in [
        'nope',
        '{}',
        '{"name":"A","email":"a@b.c","rollNumber":"X","hostel":"MH 9"}',
      ]) {
        expect(
          ProfileController(store: MemoryStore({StoreKeys.profile: junk}))
              .profile,
          isNull,
          reason: junk,
        );
      }
    });
  });

  group('in the app', () {
    testWidgets('a placed order is still there after a reload', (tester) async {
      useWidth(tester, 390, height: 844);
      final store = MemoryStore();
      await reload(tester, store, Routes.order);
      await tap(tester, 'location-rock-plaza');
      await tap(tester, 'vendor-swagat');
      await tap(tester, 'plus-${naan.id}');
      await tap(tester, 'hostel');
      await tester.tap(find.text('MH 2').last);
      await tester.pumpAndSettle();
      await tap(tester, 'review-order');
      await tap(tester, 'place-order');
      final reference = RegExp(r'DEMO-\d{4}').firstMatch(
        tester
            .widgetList<Text>(find.byType(Text))
            .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '')
            .join(' '),
      )![0]!;

      await reload(tester, store, Routes.orderPlaced);
      expect(find.text('Demo order placed'), findsOneWidget);
      expect(find.textContaining(reference), findsOneWidget);
    });

    testWidgets('sign-up details survive a reload, the password never does', (
      tester,
    ) async {
      useWidth(tester, 390, height: 844);
      final store = MemoryStore();
      await reload(tester, store, Routes.signup);

      Future<void> type(String key, String text) async {
        final field = find.byKey(ValueKey('signup-$key'));
        await tester.scrollUntilVisible(field, 200, scrollable: pageScroll);
        await tester.enterText(field, text);
        await tester.pumpAndSettle();
      }

      await type('name', 'Ravi Kumar');
      await type('email', 'ravi@example.com');
      await type('roll', '23bce7123');
      await tap(tester, 'signup-hostel');
      await tester.tap(find.text('MH 3').last);
      await tester.pumpAndSettle();
      await type('password', 'secret-words-here');
      await type('confirm', 'secret-words-here');
      await tap(tester, 'signup-submit');

      final everything = store.values.values.join('\n');
      expect(everything, contains('Ravi Kumar'));
      expect(everything, contains('23BCE7123'));
      expect(
        everything,
        isNot(contains('secret-words-here')),
        reason: 'the password must never be saved',
      );

      await reload(tester, store, Routes.signup);
      expect(find.text('Thanks, Ravi. Demo sign-up complete.'), findsOneWidget);

      await tap(tester, 'signup-forget');
      expect(store.read(StoreKeys.profile), isNull);
      expect(find.byKey(const ValueKey('signup-name')), findsOneWidget);
    });
  });
}
