/// Hostel blocks, from the Crave website (order page and sign-up page).
/// The website wrote them two ways ("MH 2" and "MH2"); this uses "MH 2".
abstract final class Hostels {
  /// Blocks the website's sign-up offered when "Male" was chosen.
  static const men = ['MH 2', 'MH 3', 'MH 4', 'MH 5', 'CB'];

  /// Blocks the website's sign-up offered when "Female" was chosen.
  static const women = ['LH 1', 'LH 2', 'LH 3', 'LH 4'];

  /// Every block, in the order the website's order page listed them.
  static const all = [
    'MH 2', 'MH 3', 'MH 4', 'MH 5', 'LH 1', 'LH 2', 'LH 3', 'LH 4', 'CB', //
  ];
}
