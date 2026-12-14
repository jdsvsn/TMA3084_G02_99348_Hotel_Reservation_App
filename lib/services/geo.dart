import 'package:latlong2/latlong.dart';

import '../models/hotel.dart';

/// Faculty of Computer Science and IT (FCSIT), UNIMAS, Kota Samarahan.
const LatLng fcsitLocation = LatLng(1.4646, 110.4301);

/// A hotel together with its distance from the user, in metres.
class HotelDistance {
  final Hotel hotel;
  final double metres;

  const HotelDistance(this.hotel, this.metres);

  String get kmText => '${(metres / 1000).toStringAsFixed(2)} km';

  String get priceText =>
      'RM ${hotel.pricePerNight.toStringAsFixed(0)} / night';

  /// Text shown after the guest taps Nearest hotel (issue #1).
  String get message =>
      'Nearest hotel: ${hotel.name}, $kmText away, $priceText';
}

/// Returns the hotel closest to [from], or null when [hotels] is empty.
HotelDistance? nearestHotel(LatLng from, List<Hotel> hotels) {
  const distance = Distance();
  HotelDistance? best;
  for (final hotel in hotels) {
    final metres = distance.as(LengthUnit.Meter, from, hotel.position);
    if (best == null || metres < best.metres) {
      best = HotelDistance(hotel, metres);
    }
  }
  return best;
}
