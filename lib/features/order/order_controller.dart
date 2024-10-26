import 'package:flutter/foundation.dart';

import '../../models/menu.dart';

/// What the person has chosen so far while placing an order.
class OrderController extends ChangeNotifier {
  OrderController({required this.menu});

  final Menu menu;

  FoodLocation? _location;
  Vendor? _vendor;

  FoodLocation? get location => _location;
  Vendor? get vendor => _vendor;

  /// Picking a different food area clears the vendor, because vendors
  /// belong to one area.
  void selectLocation(FoodLocation location) {
    if (identical(location, _location)) return;
    _location = location;
    _vendor = null;
    notifyListeners();
  }

  void selectVendor(Vendor vendor) {
    final location = _location;
    if (location == null || !location.vendors.contains(vendor)) {
      throw ArgumentError.value(
        vendor.name,
        'vendor',
        'is not a vendor at ${location?.name ?? 'no chosen food area'}',
      );
    }
    if (identical(vendor, _vendor)) return;
    _vendor = vendor;
    notifyListeners();
  }
}
