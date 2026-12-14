import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/models/hotel.dart';
import 'package:hotel_reservation_app/services/ai_service.dart';
import 'package:hotel_reservation_app/services/app_scope.dart';
import 'package:hotel_reservation_app/services/hotel_repository.dart';
import 'package:hotel_reservation_app/services/location_service.dart';
import 'package:hotel_reservation_app/theme.dart';
import 'package:latlong2/latlong.dart';

class FakeAi implements AiService {
  final String? answer;
  final List<String> asked = [];

  FakeAi({this.answer = 'Bring light clothes and an umbrella.'});

  @override
  Future<String> ask(String question) async {
    asked.add(question);
    if (answer == null) throw Exception('offline');
    return answer!;
  }
}

class FakeLocation implements LocationService {
  LocationResult result;
  bool settingsOpened = false;

  FakeLocation(this.result);

  @override
  Future<LocationResult> currentLocation() async => result;

  @override
  Future<void> openSettings() async => settingsOpened = true;
}

/// Near the Unijaya shops, closest to GoodStay.
const nearUnijaya = LatLng(1.4587, 110.4330);

Future<FakeFirebaseFirestore> seededFirestore() async {
  final db = FakeFirebaseFirestore();
  for (final h in seedHotels) {
    await db.collection('hotels').doc(h.id).set(h.toMap());
  }
  return db;
}

MockFirebaseAuth signedInAuth() => MockFirebaseAuth(
  signedIn: true,
  mockUser: MockUser(uid: 'guest-1', email: 'guest@example.com'),
);

class TestScope {
  final FirebaseAuth auth;
  final FakeFirebaseFirestore db;
  final FakeAi ai;
  final FakeLocation location;

  TestScope({
    required this.auth,
    required this.db,
    FakeAi? ai,
    FakeLocation? location,
  }) : ai = ai ?? FakeAi(),
       location =
           location ?? FakeLocation(const LocationResult.found(nearUnijaya));

  Widget wrap(Widget child) => AppScope(
    auth: auth,
    hotels: HotelRepository(db),
    ai: ai,
    location: location,
    child: MaterialApp(theme: buildAppTheme(), home: child),
  );

  Future<void> pump(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(wrap(child));
    await tester.pump();
  }
}
