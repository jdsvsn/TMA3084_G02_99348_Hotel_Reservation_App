import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/models/room.dart';
import 'package:hotel_reservation_app/validators.dart';

void main() {
  group('Validators.fullName', () {
    test('rejects empty', () => expect(Validators.fullName(''), isNotNull));
    test('rejects fewer than 3 chars', () {
      expect(Validators.fullName('Al'), 'Name must be at least 3 characters');
    });
    test(
      'accepts valid name',
      () => expect(Validators.fullName('Ali'), isNull),
    );
  });

  group('Validators.email', () {
    test('rejects empty', () => expect(Validators.email(''), isNotNull));
    test('rejects invalid', () {
      expect(Validators.email('abc@'), 'Please enter a valid email');
    });
    test('accepts valid', () {
      expect(Validators.email('ali@example.com'), isNull);
    });
  });

  group('Validators.guests', () {
    test('rejects empty', () => expect(Validators.guests(''), isNotNull));
    test('rejects non-number', () => expect(Validators.guests('x'), isNotNull));
    test('rejects 0 and 7', () {
      expect(Validators.guests('0'), 'Guests must be between 1 and 6');
      expect(Validators.guests('7'), 'Guests must be between 1 and 6');
    });
    test('accepts 1 and 6', () {
      expect(Validators.guests('1'), isNull);
      expect(Validators.guests('6'), isNull);
    });
  });

  group('Validators.nights', () {
    test('rejects empty', () => expect(Validators.nights(''), isNotNull));
    test('rejects 0 and 31', () {
      expect(Validators.nights('0'), 'Nights must be between 1 and 30');
      expect(Validators.nights('31'), 'Nights must be between 1 and 30');
    });
    test('accepts 1 and 30', () {
      expect(Validators.nights('1'), isNull);
      expect(Validators.nights('30'), isNull);
    });
  });

  group('Room', () {
    test('totalFor multiplies price by nights', () {
      const room = Room(name: 'A', type: 'T', capacity: 2, pricePerNight: 150);
      expect(room.totalFor(3), 450);
    });

    test('formatRM formats with 2 decimals', () {
      expect(Room.formatRM(450), 'RM 450.00');
    });

    test('filterByGuests keeps only rooms with enough capacity', () {
      final result = Room.filterByGuests(sampleRooms, 3);
      expect(result.map((r) => r.name), ['Borneo Family', 'Mulu Suite']);
    });

    test('filterByGuests with 1 guest returns all rooms', () {
      expect(Room.filterByGuests(sampleRooms, 1).length, sampleRooms.length);
    });
  });
}
