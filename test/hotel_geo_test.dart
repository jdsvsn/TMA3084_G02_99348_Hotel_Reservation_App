import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/models/hotel.dart';
import 'package:hotel_reservation_app/services/geo.dart';
import 'package:hotel_reservation_app/services/location_service.dart';
import 'package:latlong2/latlong.dart';

import 'helpers.dart';

void main() {
  group('Hotel', () {
    test('fromMap reads latitude and longitude from Firestore data', () {
      final h = Hotel.fromMap('x', {
        'name': 'Test Inn',
        'address': 'Somewhere',
        'latitude': 1,
        'longitude': 110.5,
        'pricePerNight': 80,
      });
      expect(h.id, 'x');
      expect(h.position, const LatLng(1, 110.5));
      expect(h.pricePerNight, 80);
    });

    test('fromMap uses defaults for missing optional fields', () {
      final h = Hotel.fromMap('y', {'latitude': 1.0, 'longitude': 2.0});
      expect(h.name, 'Unnamed hotel');
      expect(h.address, '');
      expect(h.pricePerNight, 0);
    });

    test('toMap round-trips through fromMap', () {
      final h = seedHotels.first;
      final back = Hotel.fromMap(h.id, h.toMap());
      expect(back.name, h.name);
      expect(back.latitude, h.latitude);
      expect(back.longitude, h.longitude);
    });

    test('there are five seed hotels near UNIMAS', () {
      expect(seedHotels, hasLength(5));
      for (final h in seedHotels) {
        expect(h.latitude, closeTo(1.46, 0.02));
        expect(h.longitude, closeTo(110.43, 0.02));
      }
    });
  });

  group('nearestHotel', () {
    test('returns null when there are no hotels', () {
      expect(nearestHotel(fcsitLocation, const []), isNull);
    });

    test('finds GoodStay from the Unijaya shops', () {
      final best = nearestHotel(nearUnijaya, seedHotels)!;
      expect(best.hotel.name, 'GoodStay');
      expect(best.metres, lessThan(100));
    });

    test('finds Residence 100 from the west side', () {
      final best = nearestHotel(const LatLng(1.4604, 110.4150), seedHotels)!;
      expect(best.hotel.id, 'residence-100');
    });

    test('message has name, distance and price per night (#1)', () {
      final goodStay = seedHotels.firstWhere((h) => h.id == 'goodstay');
      expect(
        HotelDistance(goodStay, 740).message,
        'Nearest hotel: GoodStay, 0.74 km away, RM 85 / night',
      );
    });

    test('kmText shows two decimals', () {
      expect(HotelDistance(seedHotels.first, 1234).kmText, '1.23 km');
    });
  });

  group('location', () {
    test('found result is ok', () {
      const r = LocationResult.found(fcsitLocation);
      expect(r.ok, isTrue);
      expect(r.problem, isNull);
    });

    test('failed result is not ok', () {
      const r = LocationResult.failed(LocationProblem.denied);
      expect(r.ok, isFalse);
      expect(r.position, isNull);
    });

    test('every problem has a clear message', () {
      expect(
        locationProblemMessage(LocationProblem.denied),
        contains('permission denied'),
      );
      expect(
        locationProblemMessage(LocationProblem.deniedForever),
        contains('Settings'),
      );
      expect(
        locationProblemMessage(LocationProblem.serviceDisabled),
        contains('GPS'),
      );
    });
  });
}
