import '../../models/menu.dart';
import 'order_controller.dart';
import 'placed_order.dart';

/// Turns placed orders into JSON-ready maps and back. A placed order keeps
/// the item names and prices it was placed with, so later menu changes
/// don't rewrite history.
abstract final class OrderCodec {
  static Map<String, Object?> placedToJson(PlacedOrder p) => {
    'reference': p.reference,
    'placedAt': p.placedAt.toIso8601String(),
    'vendorName': p.vendorName,
    'locationName': p.locationName,
    'hostel': p.hostel,
    'lines': [
      for (final l in p.lines)
        {
          'itemId': l.item.id,
          'name': l.item.name,
          'priceCents': l.item.price.value,
          'quantity': l.quantity,
          'note': l.note,
        },
    ],
    'subtotalCents': p.subtotal.value,
    'deliveryFeeCents': p.deliveryFee.value,
    'totalCents': p.total.value,
    'step': p.step.name,
  };

  /// Throws [FormatException] (or a type error) on anything malformed;
  /// callers skip that order.
  static PlacedOrder placedFromJson(Map<String, Object?> j) {
    final lines = [
      for (final raw in j['lines']! as List)
        _line((raw as Map).cast<String, Object?>()),
    ];
    if (lines.isEmpty) throw const FormatException('order without lines');
    return PlacedOrder(
      reference: j['reference']! as String,
      placedAt: DateTime.parse(j['placedAt']! as String),
      vendorName: j['vendorName']! as String,
      locationName: j['locationName']! as String,
      hostel: j['hostel']! as String,
      lines: lines,
      subtotal: Cents(j['subtotalCents']! as int),
      deliveryFee: Cents(j['deliveryFeeCents']! as int),
      total: Cents(j['totalCents']! as int),
      step: DeliveryStep.values.byName(j['step']! as String),
    );
  }

  static OrderLine _line(Map<String, Object?> j) {
    final quantity = j['quantity']! as int;
    if (quantity < 1) throw const FormatException('quantity below 1');
    return OrderLine(
      item: MenuItem(
        id: j['itemId']! as String,
        name: j['name']! as String,
        price: Cents(j['priceCents']! as int),
      ),
      quantity: quantity,
      note: j['note']! as String,
    );
  }
}
