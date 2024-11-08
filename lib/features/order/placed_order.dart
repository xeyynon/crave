import '../../models/menu.dart';
import 'order_controller.dart';

/// Where a placed order is, in the website's four steps. In this demo the
/// person moves it forward themselves; nothing moves on its own.
enum DeliveryStep {
  placed('Order placed'),
  preparing('Preparing'),
  outForDelivery('Out for delivery'),
  delivered('Delivered');

  const DeliveryStep(this.label);

  final String label;

  /// The step after this one, or null once delivered.
  DeliveryStep? get next =>
      index + 1 < values.length ? values[index + 1] : null;
}

/// A snapshot of an order at the moment it was placed. Only [step] changes
/// afterwards; starting a new order doesn't touch it.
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
    this.step = DeliveryStep.placed,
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
  final DeliveryStep step;

  int get itemCount => lines.fold(0, (sum, l) => sum + l.quantity);

  PlacedOrder withStep(DeliveryStep step) => PlacedOrder(
    reference: reference,
    placedAt: placedAt,
    vendorName: vendorName,
    locationName: locationName,
    hostel: hostel,
    lines: lines,
    subtotal: subtotal,
    deliveryFee: deliveryFee,
    total: total,
    step: step,
  );
}
