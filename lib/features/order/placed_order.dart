import '../../models/menu.dart';
import 'order_controller.dart';

/// A snapshot of an order at the moment it was placed. It doesn't change
/// when a new order is started.
class PlacedOrder {
  const PlacedOrder({
    required this.reference,
    required this.placedAt,
    required this.vendorName,
    required this.locationName,
    required this.hostel,
    required this.lines,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
  });

  /// Demo reference such as "DEMO-4821". Not a real order number.
  final String reference;
  final DateTime placedAt;
  final String vendorName;
  final String locationName;
  final String hostel;
  final List<OrderLine> lines;
  final Cents subtotal;
  final Cents deliveryFee;
  final Cents total;

  int get itemCount => lines.fold(0, (sum, l) => sum + l.quantity);
}
