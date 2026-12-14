import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/booking.dart';
import '../models/hotel.dart';

/// Reads hotels and writes reservations in Cloud Firestore.
class HotelRepository {
  final FirebaseFirestore db;

  HotelRepository(this.db);

  CollectionReference<Map<String, dynamic>> get _hotels =>
      db.collection('hotels');
  CollectionReference<Map<String, dynamic>> get _reservations =>
      db.collection('reservations');

  Stream<List<Hotel>> watchHotels() => _hotels.snapshots().map(
    (snap) => snap.docs.map((d) => Hotel.fromMap(d.id, d.data())).toList(),
  );

  Future<String> addReservation({
    required String userId,
    required String userEmail,
    required Booking booking,
  }) async {
    final doc = await _reservations.add({
      'userId': userId,
      'userEmail': userEmail,
      'guestName': booking.guestName,
      'roomName': booking.room.name,
      'guests': booking.guests,
      'nights': booking.nights,
      'total': booking.total,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  Stream<List<Map<String, dynamic>>> watchMyReservations(String userId) =>
      _reservations
          .where('userId', isEqualTo: userId)
          .snapshots()
          .map((s) => s.docs.map((d) => d.data()).toList());
}
