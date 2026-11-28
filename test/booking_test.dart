import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/models/booking.dart';
import 'package:hotel_reservation_app/models/room.dart';

const deluxe = Room(
  name: 'Rajang Deluxe',
  type: 'Double',
  capacity: 2,
  pricePerNight: 180,
);

Booking bookingFor(int nights, {Room room = deluxe}) =>
    Booking(guestName: 'Ali', room: room, guests: 2, nights: nights);

void main() {
  group('REQ-12 AC2: subtotal', () {
    test('subtotal = price per night x nights', () {
      expect(bookingFor(3).subtotal, 540.00);
      expect(bookingFor(1).subtotal, 180.00);
    });
  });

  group('REQ-12 AC3: 10% discount for 7+ nights', () {
    test('exactly 7 nights gets the discount', () {
      final b = bookingFor(7);
      expect(b.hasDiscount, isTrue);
      expect(b.subtotal, 1260.00);
      expect(b.discount, 126.00);
      expect(b.total, 1134.00);
    });

    test('30 nights (max) gets the discount', () {
      const suite = Room(
        name: 'Mulu Suite',
        type: 'Suite',
        capacity: 6,
        pricePerNight: 550,
      );
      final b = bookingFor(30, room: suite);
      expect(b.subtotal, 16500.00);
      expect(b.discount, 1650.00);
      expect(b.total, 14850.00);
    });

    test('discount rounds half a sen up (R4)', () {
      const odd = Room(
        name: 'Odd',
        type: 'Single',
        capacity: 1,
        pricePerNight: 123.45,
      );
      final b = bookingFor(7, room: odd);
      expect(b.subtotal, 864.15);
      expect(b.discount, 86.42); // 86.415 -> 86.42
      expect(b.total, 777.73);
    });
  });

  group('REQ-12 AC4: no discount under 7 nights', () {
    test('6 nights (boundary) has no discount', () {
      final b = bookingFor(6);
      expect(b.hasDiscount, isFalse);
      expect(b.discount, 0);
      expect(b.total, b.subtotal);
      expect(b.total, 1080.00);
    });

    test('1 night has no discount', () {
      final b = bookingFor(1);
      expect(b.hasDiscount, isFalse);
      expect(b.total, 180.00);
    });
  });

  group('REQ-12 shared pricing helpers', () {
    test('qualifiesForDiscount boundary is 7 nights', () {
      expect(Booking.qualifiesForDiscount(6), isFalse);
      expect(Booking.qualifiesForDiscount(7), isTrue);
    });

    test('totalFor matches the Booking total', () {
      for (final nights in [1, 6, 7, 30]) {
        expect(Booking.totalFor(deluxe, nights), bookingFor(nights).total);
      }
    });
  });
}
