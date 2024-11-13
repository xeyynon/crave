import 'package:flutter_test/flutter_test.dart';

import 'package:crave/app/app.dart';
import 'package:crave/app/router.dart';
import 'package:crave/core/storage/local_store.dart';
import 'package:crave/data/sample_menu.dart';
import 'package:crave/features/order/order_controller.dart';
import 'package:crave/features/signup/profile.dart';

import 'helpers.dart';

/// Saved data that fills every page: two placed orders (one with a long
/// note), a complete order in progress, and saved sign-up details.
Future<MemoryStore> fullStore() async {
  final store = MemoryStore();
  final cakes = sampleMenu.locations[1].vendors.firstWhere(
    (v) => v.name == 'Cake Stories',
  );
  final redVelvet = cakes.items.firstWhere(
    (i) => i.name == 'Red Velvet Cake Slice',
  );
  var n = 1000;
  final order = OrderController(
    menu: sampleMenu,
    store: store,
    newReference: () => 'DEMO-${n++}',
  );
  for (var k = 0; k < 2; k++) {
    order
      ..selectLocation(sampleMenu.locations[1])
      ..selectVendor(cakes)
      ..increment(redVelvet)
      ..increment(redVelvet)
      ..setNote(redVelvet, 'Please write "Happy birthday Ananya" on it ' * 3)
      ..selectHostel('LH 4')
      ..placeDemoOrder();
  }
  order
    ..selectLocation(sampleMenu.locations[1])
    ..selectVendor(cakes)
    ..increment(redVelvet);
  await ProfileController(store: store).save(
    const SavedProfile(
      name: 'Venkata Sai Krishna Anjana Jyothi Nalla',
      email: 'venkata.sai.krishna.anjana.jyothi@vitapstudent.example',
      rollNumber: '23BCE7123',
      hostel: 'LH 4',
    ),
  );
  return store;
}

void main() {
  const pages = [
    Routes.home,
    Routes.order,
    Routes.orderReview,
    Routes.orderPlaced,
    Routes.orders,
    '${Routes.orders}/DEMO-1000',
    Routes.signup,
    Routes.survey,
    '/no-such-page',
  ];

  for (final path in pages) {
    for (final width in const [360.0, 1280.0]) {
      for (final scale in const [1.0, 1.5, 2.0]) {
        testWidgets('$path fits at ${width}px, text size $scale', (
          tester,
        ) async {
          useWidth(tester, width, height: 844);
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          final store = await fullStore();
          await tester.pumpWidget(
            CraveApp(initialLocation: path, store: store),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
