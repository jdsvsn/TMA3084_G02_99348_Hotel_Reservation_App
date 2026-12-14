import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/main.dart';
import 'package:hotel_reservation_app/models/booking.dart';
import 'package:hotel_reservation_app/models/room.dart';
import 'package:hotel_reservation_app/screens/account_screen.dart';
import 'package:hotel_reservation_app/screens/ask_gemini_screen.dart';
import 'package:hotel_reservation_app/screens/auth_screen.dart';
import 'package:hotel_reservation_app/screens/booking_summary_screen.dart';
import 'package:hotel_reservation_app/screens/home_shell.dart';
import 'package:hotel_reservation_app/services/hotel_repository.dart';

import 'helpers.dart';

void main() {
  group('HotelRepository', () {
    test('watchHotels returns the hotels collection', () async {
      final repo = HotelRepository(await seededFirestore());
      final hotels = await repo.watchHotels().first;
      expect(hotels.map((h) => h.name), contains('GoodStay'));
      expect(hotels, hasLength(5));
    });

    test('addReservation stores the booking for the user', () async {
      final db = await seededFirestore();
      final repo = HotelRepository(db);
      await repo.addReservation(
        userId: 'u1',
        userEmail: 'u1@example.com',
        booking: Booking(
          guestName: 'Ali',
          room: sampleRooms[1],
          guests: 2,
          nights: 3,
        ),
      );
      final mine = await repo.watchMyReservations('u1').first;
      expect(mine, hasLength(1));
      expect(mine.single['roomName'], 'Rajang Deluxe');
      expect(mine.single['total'], 540);
      expect(await repo.watchMyReservations('other').first, isEmpty);
    });
  });

  group('AuthScreen', () {
    testWidgets('empty form shows email and password errors', (tester) async {
      final scope = TestScope(
        auth: MockFirebaseAuth(),
        db: await seededFirestore(),
      );
      await scope.pump(tester, const AuthScreen());
      await tester.tap(find.byKey(const Key('authSubmit')));
      await tester.pump();
      expect(find.text('Please enter your email'), findsOneWidget);
      expect(find.text('Please enter a password'), findsOneWidget);
    });

    testWidgets('short password is rejected', (tester) async {
      final scope = TestScope(
        auth: MockFirebaseAuth(),
        db: await seededFirestore(),
      );
      await scope.pump(tester, const AuthScreen());
      await tester.enterText(find.byKey(const Key('authEmail')), 'a@b.com');
      await tester.enterText(find.byKey(const Key('authPassword')), '123');
      await tester.tap(find.byKey(const Key('authSubmit')));
      await tester.pump();
      expect(
        find.text('Password must be at least 6 characters'),
        findsOneWidget,
      );
    });

    testWidgets('toggle switches between sign in and sign up', (tester) async {
      final scope = TestScope(
        auth: MockFirebaseAuth(),
        db: await seededFirestore(),
      );
      await scope.pump(tester, const AuthScreen());
      expect(find.text('Sign in'), findsOneWidget);
      await tester.tap(find.byKey(const Key('authToggle')));
      await tester.pump();
      expect(find.text('Sign up'), findsOneWidget);
      expect(find.text('Create your account'), findsOneWidget);
    });

    testWidgets('sign up creates a Firebase user', (tester) async {
      final auth = MockFirebaseAuth();
      final scope = TestScope(auth: auth, db: await seededFirestore());
      await scope.pump(tester, const AuthScreen());
      await tester.tap(find.byKey(const Key('authToggle')));
      await tester.pump();
      await tester.enterText(
        find.byKey(const Key('authEmail')),
        'new@guest.com',
      );
      await tester.enterText(
        find.byKey(const Key('authPassword')),
        'secret123',
      );
      await tester.tap(find.byKey(const Key('authSubmit')));
      await tester.pumpAndSettle();
      expect(auth.currentUser?.email, 'new@guest.com');
    });

    testWidgets('sign in with existing account', (tester) async {
      final auth = MockFirebaseAuth(mockUser: MockUser(email: 'old@guest.com'));
      final scope = TestScope(auth: auth, db: await seededFirestore());
      await scope.pump(tester, const AuthScreen());
      await tester.enterText(
        find.byKey(const Key('authEmail')),
        'old@guest.com',
      );
      await tester.enterText(
        find.byKey(const Key('authPassword')),
        'secret123',
      );
      await tester.tap(find.byKey(const Key('authSubmit')));
      await tester.pumpAndSettle();
      expect(auth.currentUser, isNotNull);
    });
  });

  group('AuthGate', () {
    testWidgets('signed out shows the sign-in screen', (tester) async {
      final scope = TestScope(
        auth: MockFirebaseAuth(),
        db: await seededFirestore(),
      );
      await scope.pump(tester, const AuthGate(showMapTiles: false));
      await tester.pump();
      expect(find.byType(AuthScreen), findsOneWidget);
    });

    testWidgets('signed in shows the home tabs', (tester) async {
      final scope = TestScope(
        auth: signedInAuth(),
        db: await seededFirestore(),
      );
      await scope.pump(tester, const AuthGate(showMapTiles: false));
      await tester.pump();
      expect(find.byType(HomeShell), findsOneWidget);
      await tester.tap(find.text('Ask Gemini').last);
      await tester.pump();
      expect(find.byType(AskGeminiScreen), findsOneWidget);
    });
  });

  group('AskGeminiScreen', () {
    testWidgets('shows the question and Gemini answer', (tester) async {
      final ai = FakeAi();
      final scope = TestScope(
        auth: signedInAuth(),
        db: await seededFirestore(),
        ai: ai,
      );
      await scope.pump(tester, const AskGeminiScreen());
      await tester.enterText(
        find.byKey(const Key('questionField')),
        'What to pack?',
      );
      await tester.tap(find.byKey(const Key('askButton')));
      await tester.pumpAndSettle();
      expect(ai.asked, ['What to pack?']);
      expect(find.text('What to pack?'), findsOneWidget);
      expect(find.text('Bring light clothes and an umbrella.'), findsOneWidget);
    });

    testWidgets('empty question is not sent', (tester) async {
      final ai = FakeAi();
      final scope = TestScope(
        auth: signedInAuth(),
        db: await seededFirestore(),
        ai: ai,
      );
      await scope.pump(tester, const AskGeminiScreen());
      await tester.tap(find.byKey(const Key('askButton')));
      await tester.pump();
      expect(ai.asked, isEmpty);
    });

    testWidgets('error shows a friendly message', (tester) async {
      final scope = TestScope(
        auth: signedInAuth(),
        db: await seededFirestore(),
        ai: FakeAi(answer: null),
      );
      await scope.pump(tester, const AskGeminiScreen());
      await tester.enterText(find.byKey(const Key('questionField')), 'Hi');
      await tester.tap(find.byKey(const Key('askButton')));
      await tester.pumpAndSettle();
      expect(find.textContaining('not available'), findsOneWidget);
    });
  });

  group('Account and reservations', () {
    testWidgets('confirm saves a reservation that Account lists', (
      tester,
    ) async {
      final db = await seededFirestore();
      final auth = signedInAuth();
      final scope = TestScope(auth: auth, db: db);
      await scope.pump(
        tester,
        BookingSummaryScreen(
          booking: Booking(
            guestName: 'Ali',
            room: sampleRooms[0],
            guests: 1,
            nights: 2,
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('confirmButton')));
      await tester.pumpAndSettle();
      expect(find.textContaining('(saved)'), findsOneWidget);
      final saved = await db.collection('reservations').get();
      expect(saved.docs.single.data()['userId'], 'guest-1');

      await scope.pump(tester, const AccountScreen());
      await tester.pumpAndSettle();
      expect(find.text('guest@example.com'), findsOneWidget);
      expect(find.text('Kenyalang Single'), findsOneWidget);
      expect(find.text('RM 240.00'), findsOneWidget);
    });

    testWidgets('account with no bookings and sign out', (tester) async {
      final auth = signedInAuth();
      final scope = TestScope(auth: auth, db: await seededFirestore());
      await scope.pump(tester, const AccountScreen());
      await tester.pumpAndSettle();
      expect(find.text('No reservations yet.'), findsOneWidget);
      await tester.tap(find.byKey(const Key('signOutButton')));
      await tester.pump();
      expect(auth.currentUser, isNull);
    });
  });
}
