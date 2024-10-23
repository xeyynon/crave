/// Food places, their vendors and what each vendor sells.
library;

/// A price in cents, so adding items up never drifts (no floating point).
extension type const Cents(int value) {
  /// "$8.00" style text.
  String format() {
    final whole = value ~/ 100;
    final part = (value % 100).toString().padLeft(2, '0');
    return '\$$whole.$part';
  }

  Cents operator +(Cents other) => Cents(value + other.value);
  Cents operator *(int times) => Cents(value * times);
}

class MenuItem {
  const MenuItem({required this.id, required this.name, required this.price});

  final String id;
  final String name;
  final Cents price;
}

class Vendor {
  const Vendor({required this.id, required this.name, required this.items});

  final String id;
  final String name;
  final List<MenuItem> items;
}

/// A food area on campus, e.g. Food Street.
class FoodLocation {
  const FoodLocation({
    required this.id,
    required this.name,
    required this.vendors,
  });

  final String id;
  final String name;
  final List<Vendor> vendors;
}

class Menu {
  const Menu({
    required this.locations,
    required this.deliveryFee,
    required this.isSample,
  });

  final List<FoodLocation> locations;
  final Cents deliveryFee;

  /// True while the vendors, items and prices are sample data, not real ones.
  /// The order screens must say so.
  final bool isSample;
}
