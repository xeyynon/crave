import 'package:flutter_test/flutter_test.dart';

import 'package:crave/data/campus.dart';
import 'package:crave/data/sample_menu.dart';
import 'package:crave/models/menu.dart';

void main() {
  group('Cents', () {
    test('formats as dollars and cents', () {
      expect(const Cents(800).format(), r'$8.00');
      expect(const Cents(750).format(), r'$7.50');
      expect(const Cents(5).format(), r'$0.05');
      expect(const Cents(0).format(), r'$0.00');
      expect(const Cents(123456).format(), r'$1234.56');
    });

    test('adds and multiplies exactly', () {
      // 0.1 + 0.2 style drift can't happen with whole cents.
      expect((const Cents(10) + const Cents(20)).value, 30);
      expect((const Cents(350) * 3).value, 1050);
    });
  });

  group('sample menu (copied from the website script.js)', () {
    final vendors = [for (final l in sampleMenu.locations) ...l.vendors];
    final items = [for (final v in vendors) ...v.items];

    test('is marked as sample data', () {
      expect(sampleMenu.isSample, isTrue);
    });

    test('has the website\'s 3 locations, 8 vendors and 28 items', () {
      expect(sampleMenu.locations.map((l) => l.name), [
        'Rock Plaza',
        'Food Street',
        'Maggie Hotspot',
      ]);
      expect(vendors, hasLength(8));
      expect(items, hasLength(28));
    });

    test('vendors sit under the same locations as on the website', () {
      Map<String, List<String>> byLocation() => {
        for (final l in sampleMenu.locations)
          l.name: [for (final v in l.vendors) v.name],
      };
      expect(byLocation(), {
        'Rock Plaza': ['Swagat', 'Olive'],
        'Food Street': [
          'Bits and Bytes',
          'Zu Zu',
          'Oasis Restaurant',
          'Cake Stories',
          'Ice Cream Bakery',
        ],
        'Maggie Hotspot': ['Maggie Hotspot'],
      });
    });

    test('spot-check prices against the website', () {
      Cents priceOf(String name) =>
          items.firstWhere((i) => i.name == name).price;
      expect(priceOf('Paneer Butter Masala').format(), r'$8.00');
      expect(priceOf('Dal Makhani').format(), r'$7.50');
      expect(priceOf('Fish Curry').format(), r'$12.00');
      expect(priceOf('Vanilla Ice Cream').format(), r'$1.50');
      expect(priceOf('Cheese Maggi').format(), r'$3.00');
      expect(sampleMenu.deliveryFee.format(), r'$2.00');
    });

    test('every vendor has items and every price is above zero', () {
      for (final v in vendors) {
        expect(v.items, isNotEmpty, reason: v.name);
      }
      for (final i in items) {
        expect(i.price.value, greaterThan(0), reason: i.name);
      }
    });

    test('ids are unique', () {
      final ids = [
        for (final l in sampleMenu.locations) l.id,
        for (final v in vendors) 'vendor:${v.id}',
        for (final i in items) 'item:${i.id}',
      ];
      expect(ids.toSet(), hasLength(ids.length));
    });
  });

  group('hostels', () {
    test('men\'s and women\'s blocks together make every block', () {
      expect({...Hostels.men, ...Hostels.women}, Hostels.all.toSet());
      expect(Hostels.men.toSet().intersection(Hostels.women.toSet()), isEmpty);
    });

    test('one spelling: a space before the number', () {
      for (final h in Hostels.all.where((h) => h != 'CB')) {
        expect(h, matches(RegExp(r'^[ML]H \d$')), reason: h);
      }
    });
  });
}
