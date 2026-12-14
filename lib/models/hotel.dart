import 'package:latlong2/latlong.dart';

/// A hotel stored in the Firestore `hotels` collection.
class Hotel {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final double pricePerNight;

  const Hotel({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.pricePerNight,
  });

  LatLng get position => LatLng(latitude, longitude);

  factory Hotel.fromMap(String id, Map<String, dynamic> data) => Hotel(
    id: id,
    name: data['name'] as String? ?? 'Unnamed hotel',
    address: data['address'] as String? ?? '',
    latitude: (data['latitude'] as num).toDouble(),
    longitude: (data['longitude'] as num).toDouble(),
    pricePerNight: (data['pricePerNight'] as num? ?? 0).toDouble(),
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'address': address,
    'latitude': latitude,
    'longitude': longitude,
    'pricePerNight': pricePerNight,
  };
}

/// Hotels around UNIMAS, Kota Samarahan (coordinates from OpenStreetMap).
const List<Hotel> seedHotels = [
  Hotel(
    id: 'my-inn-hotel',
    name: 'MY INN Hotel',
    address: 'Lot 1508, Kuching-Samarahan Expressway',
    latitude: 1.46083,
    longitude: 110.42002,
    pricePerNight: 110,
  ),
  Hotel(
    id: 'a-residence',
    name: 'A Residence',
    address: 'Lot 18, Unijaya Commercial Centre',
    latitude: 1.45939,
    longitude: 110.43296,
    pricePerNight: 95,
  ),
  Hotel(
    id: 'goodstay',
    name: 'GoodStay',
    address: 'Lot 11, Unijaya, Jalan Datuk Mohd. Musa',
    latitude: 1.45888,
    longitude: 110.43298,
    pricePerNight: 85,
  ),
  Hotel(
    id: 'hostel21',
    name: 'HOSTEL21',
    address: 'SL21, Jalan Datuk Mohd. Musa',
    latitude: 1.45969,
    longitude: 110.43305,
    pricePerNight: 60,
  ),
  Hotel(
    id: 'residence-100',
    name: 'Residence 100',
    address: 'Lorong Uni Garden 7D, Taman Uni-Garden',
    latitude: 1.46041,
    longitude: 110.41560,
    pricePerNight: 120,
  ),
];
