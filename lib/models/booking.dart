import 'room.dart';

/// A guest's chosen room plus the price breakdown (REQ-12).
///
/// Money is calculated in whole sen (cents) to avoid floating-point
/// rounding errors, then exposed as RM doubles for display.
class Booking {
  /// Minimum nights for the long-stay discount (REQ-12 R2).
  static const int discountMinNights = 7;

  /// Long-stay discount in percent (REQ-12 R2).
  static const int discountPercent = 10;

  final String guestName;
  final Room room;
  final int guests;
  final int nights;

  const Booking({
    required this.guestName,
    required this.room,
    required this.guests,
    required this.nights,
  });

  /// Whether a stay of [nights] gets the long-stay discount (R2).
  static bool qualifiesForDiscount(int nights) => nights >= discountMinNights;

  static int _subtotalCents(Room room, int nights) =>
      (room.pricePerNight * 100).round() * nights;

  static int _discountCents(int subtotalCents, int nights) =>
      qualifiesForDiscount(nights)
      ? (subtotalCents * discountPercent / 100).round()
      : 0;

  /// Final price for [room] over [nights], after any discount (R1-R4).
  /// Shared by the room list, the selection SnackBar and the summary.
  static double totalFor(Room room, int nights) {
    final subtotal = _subtotalCents(room, nights);
    return (subtotal - _discountCents(subtotal, nights)) / 100;
  }

  bool get hasDiscount => qualifiesForDiscount(nights);

  int get subtotalCents => _subtotalCents(room, nights);
  int get discountCents => _discountCents(subtotalCents, nights);
  int get totalCents => subtotalCents - discountCents;

  double get subtotal => subtotalCents / 100;
  double get discount => discountCents / 100;
  double get total => totalCents / 100;
}
