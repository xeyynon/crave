import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../core/storage/local_store.dart';
import '../../data/campus.dart';
import '../../models/menu.dart';
import 'order_codec.dart';
import 'placed_order.dart';

/// Something the order still needs before it can be reviewed.
/// The order of the values is the order they're shown in.
enum OrderProblem {
  noLocation('Choose a food area.'),
  noVendor('Choose a vendor.'),
  noItems('Add at least one item.'),
  noHostel('Choose your hostel.');

  const OrderProblem(this.message);

  /// What the person should do, shown on screen.
  final String message;
}

/// "DEMO-" and four digits. Clearly not a real order number.
String randomDemoReference([Random? random]) =>
    'DEMO-${(random ?? Random()).nextInt(9000) + 1000}';

/// What the person has chosen so far while placing an order.
class OrderController extends ChangeNotifier {
  /// With a [store], the order in progress and the placed orders are
  /// restored at start and saved after every change.
  OrderController({
    required this.menu,
    String Function()? newReference,
    DateTime Function()? clock,
    this._store,
  }) : _newReference = newReference ?? randomDemoReference,
       _clock = clock ?? DateTime.now {
    _restore();
  }

  final Menu menu;
  final String Function() _newReference;
  final DateTime Function() _clock;
  final LocalStore? _store;

  /// How many placed orders are kept. Older ones are dropped.
  static const historyLimit = 20;

  /// Placed demo orders, newest first.
  final _history = <PlacedOrder>[];

  List<PlacedOrder> get history => List.unmodifiable(_history);

  /// The most recent demo order, or null if none was placed yet.
  PlacedOrder? get lastPlaced => _history.isEmpty ? null : _history.first;

  /// The placed order with this demo reference, or null.
  PlacedOrder? placedByReference(String reference) =>
      _history.where((p) => p.reference == reference).firstOrNull;

  /// Demo tracking: moves an order (the latest one unless [reference] is
  /// given) to its next step. Does nothing once it's delivered. Only ever
  /// called by a button press.
  void advanceDemoDelivery({String? reference}) {
    final index = reference == null
        ? (_history.isEmpty ? -1 : 0)
        : _history.indexWhere((p) => p.reference == reference);
    if (index < 0) {
      throw StateError('No placed order ${reference ?? ''}'.trim());
    }
    final placed = _history[index];
    final next = placed.step.next;
    if (next == null) return;
    _history[index] = placed.withStep(next);
    notifyListeners();
  }

  /// Removes every placed demo order from history (and from this browser).
  /// The order in progress is kept.
  void clearHistory() {
    if (_history.isEmpty) return;
    _history.clear();
    notifyListeners();
  }

  /// A demo reference not already used by an order in history, so each
  /// order's page address is unique.
  String _uniqueReference() {
    final taken = {for (final p in _history) p.reference};
    for (var i = 0; i < 50; i++) {
      final candidate = _newReference();
      if (!taken.contains(candidate)) return candidate;
    }
    throw StateError('Could not find an unused demo reference');
  }

  /// Records a demo order (nothing is sent anywhere) and starts a fresh one.
  /// The hostel is kept, since it's where the person lives.
  PlacedOrder placeDemoOrder() {
    if (!isReady) {
      throw StateError('Order is not complete: ${problems.join(', ')}');
    }
    final placed = PlacedOrder(
      reference: _uniqueReference(),
      placedAt: _clock(),
      vendorName: _vendor!.name,
      locationName: _location!.name,
      hostel: _hostel!,
      lines: lines,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      total: total,
    );
    _history.insert(0, placed);
    if (_history.length > historyLimit) {
      _history.removeRange(historyLimit, _history.length);
    }
    _location = null;
    _vendor = null;
    _clearItems();
    notifyListeners();
    return placed;
  }

  /// Most of one item a single order can hold. Shown on screen.
  static const maxPerItem = 10;

  /// Longest special-instructions note, in characters. Shown on screen.
  static const maxNoteLength = 120;

  FoodLocation? _location;
  Vendor? _vendor;
  String? _hostel;
  final _quantities = <String, int>{};
  final _notes = <String, String>{};

  FoodLocation? get location => _location;
  Vendor? get vendor => _vendor;

  /// Where to deliver. Kept when the food area or vendor changes.
  String? get hostel => _hostel;

  /// Everything still missing, in display order. Empty = ready to review.
  List<OrderProblem> get problems => [
    if (_location == null) OrderProblem.noLocation,
    if (_vendor == null) OrderProblem.noVendor,
    if (itemCount == 0) OrderProblem.noItems,
    if (_hostel == null) OrderProblem.noHostel,
  ];

  bool get isReady => problems.isEmpty;

  void selectHostel(String hostel) {
    if (!Hostels.all.contains(hostel)) {
      throw ArgumentError.value(hostel, 'hostel', 'is not a hostel block');
    }
    if (hostel == _hostel) return;
    _hostel = hostel;
    notifyListeners();
  }

  /// Total number of items chosen (2 naan + 1 dal = 3).
  int get itemCount => _quantities.values.fold(0, (a, b) => a + b);

  int quantityOf(MenuItem item) => _quantities[item.id] ?? 0;
  String noteOf(MenuItem item) => _notes[item.id] ?? '';

  /// Chosen items, in the vendor's menu order.
  List<OrderLine> get lines {
    final vendor = _vendor;
    if (vendor == null) return const [];
    return [
      for (final item in vendor.items)
        if (quantityOf(item) > 0)
          OrderLine(
            item: item,
            quantity: quantityOf(item),
            note: noteOf(item).trim(),
          ),
    ];
  }

  /// Cost of the items, before delivery.
  Cents get subtotal =>
      lines.fold(const Cents(0), (sum, line) => sum + line.total);

  /// One flat fee per order (the website's "$2.00"). Nothing to deliver,
  /// nothing to charge.
  Cents get deliveryFee => itemCount == 0 ? const Cents(0) : menu.deliveryFee;

  Cents get total => subtotal + deliveryFee;

  /// Picking a different food area clears the vendor and the items, because
  /// vendors belong to one area.
  void selectLocation(FoodLocation location) {
    if (identical(location, _location)) return;
    _location = location;
    _vendor = null;
    _clearItems();
    notifyListeners();
  }

  /// One order comes from one vendor, so changing vendor clears the items.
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
    _clearItems();
    notifyListeners();
  }

  void increment(MenuItem item) {
    _checkSold(item);
    final now = quantityOf(item);
    if (now >= maxPerItem) return;
    _quantities[item.id] = now + 1;
    notifyListeners();
  }

  /// Going down to zero also drops the item's note.
  void decrement(MenuItem item) {
    _checkSold(item);
    final now = quantityOf(item);
    if (now == 0) return;
    if (now == 1) {
      _quantities.remove(item.id);
      _notes.remove(item.id);
    } else {
      _quantities[item.id] = now - 1;
    }
    notifyListeners();
  }

  /// Notes only exist for items in the order; extra length is cut off.
  void setNote(MenuItem item, String note) {
    _checkSold(item);
    if (quantityOf(item) == 0) {
      throw StateError('Add ${item.name} before writing instructions for it');
    }
    final clipped = note.length > maxNoteLength
        ? note.substring(0, maxNoteLength)
        : note;
    if (clipped.trim().isEmpty) {
      _notes.remove(item.id);
    } else {
      _notes[item.id] = clipped;
    }
    notifyListeners();
  }

  void _clearItems() {
    _quantities.clear();
    _notes.clear();
  }

  /// Every change is saved straight away (when there's a store).
  @override
  void notifyListeners() {
    super.notifyListeners();
    _save();
  }

  void _save() {
    final store = _store;
    if (store == null) return;
    final data = {
      'draft': {
        'locationId': _location?.id,
        'vendorId': _vendor?.id,
        'hostel': _hostel,
        'quantities': _quantities,
        'notes': _notes,
      },
      'history': [for (final p in _history) OrderCodec.placedToJson(p)],
    };
    store.write(StoreKeys.order, jsonEncode(data)).catchError((Object e) {
      debugPrint('Could not save the order: $e');
    });
  }

  /// Loads what was saved. Anything unreadable or no longer on the menu is
  /// left out; broken saved data never stops the app from opening.
  void _restore() {
    final raw = _store?.read(StoreKeys.order);
    if (raw == null) return;
    Map<String, Object?> data;
    try {
      data = (jsonDecode(raw) as Map).cast<String, Object?>();
    } catch (e) {
      debugPrint('Ignoring unreadable saved order: $e');
      return;
    }

    for (final entry in (data['history'] as List? ?? const [])) {
      if (_history.length >= historyLimit) break;
      try {
        _history.add(
          OrderCodec.placedFromJson((entry as Map).cast<String, Object?>()),
        );
      } catch (e) {
        debugPrint('Skipping an unreadable saved order: $e');
      }
    }

    try {
      final draft = (data['draft']! as Map).cast<String, Object?>();
      final hostel = draft['hostel'] as String?;
      if (hostel != null && Hostels.all.contains(hostel)) _hostel = hostel;

      final location = menu.locations
          .where((l) => l.id == draft['locationId'])
          .firstOrNull;
      if (location == null) return;
      _location = location;

      final vendor = location.vendors
          .where((v) => v.id == draft['vendorId'])
          .firstOrNull;
      if (vendor == null) return;
      _vendor = vendor;

      final quantities = (draft['quantities'] as Map? ?? const {});
      final notes = (draft['notes'] as Map? ?? const {});
      for (final item in vendor.items) {
        final q = quantities[item.id];
        if (q is! int || q < 1) continue;
        _quantities[item.id] = q.clamp(1, maxPerItem);
        final note = notes[item.id];
        if (note is String && note.trim().isNotEmpty) {
          _notes[item.id] = note.length > maxNoteLength
              ? note.substring(0, maxNoteLength)
              : note;
        }
      }
    } catch (e) {
      debugPrint('Ignoring unreadable saved order in progress: $e');
    }
  }

  void _checkSold(MenuItem item) {
    final vendor = _vendor;
    if (vendor == null || !vendor.items.contains(item)) {
      throw ArgumentError.value(
        item.name,
        'item',
        'is not on the menu of ${vendor?.name ?? 'no chosen vendor'}',
      );
    }
  }
}

/// One chosen item in the order: "2 x Butter Naan, $4.00".
class OrderLine {
  const OrderLine({
    required this.item,
    required this.quantity,
    required this.note,
  });

  final MenuItem item;
  final int quantity;

  /// Special instructions, already trimmed; empty when there are none.
  final String note;

  Cents get total => item.price * quantity;
}
