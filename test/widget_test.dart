import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/main.dart';
import 'package:hotel_reservation_app/models/room.dart';
import 'package:hotel_reservation_app/screens/room_list_screen.dart';

Future<void> fillForm(
  WidgetTester tester, {
  String name = 'Ali Ahmad',
  String email = 'ali@example.com',
  String guests = '3',
  String nights = '2',
}) async {
  await tester.enterText(find.byKey(const Key('nameField')), name);
  await tester.enterText(find.byKey(const Key('emailField')), email);
  await tester.enterText(find.byKey(const Key('guestsField')), guests);
  await tester.enterText(find.byKey(const Key('nightsField')), nights);
}

void main() {
  testWidgets('submitting empty form shows 4 error messages', (tester) async {
    await tester.pumpWidget(const HotelReservationApp());
    await tester.tap(find.byKey(const Key('searchButton')));
    await tester.pump();

    expect(find.text('Please enter your full name'), findsOneWidget);
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter number of guests'), findsOneWidget);
    expect(find.text('Please enter number of nights'), findsOneWidget);
    expect(find.byType(RoomListScreen), findsNothing);
  });

  testWidgets('valid form navigates to room list', (tester) async {
    await tester.pumpWidget(const HotelReservationApp());
    await fillForm(tester);
    await tester.tap(find.byKey(const Key('searchButton')));
    await tester.pumpAndSettle();

    expect(find.byType(RoomListScreen), findsOneWidget);
    expect(find.text('Available Rooms'), findsOneWidget);
    expect(find.text('Hi Ali Ahmad - 3 guest(s), 2 night(s)'), findsOneWidget);
  });

  testWidgets('room list only shows rooms that fit guest count', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RoomListScreen(guestName: 'Ali', guests: 3, nights: 2),
      ),
    );

    for (final room in sampleRooms) {
      expect(
        find.text(room.name),
        room.capacity >= 3 ? findsOneWidget : findsNothing,
      );
    }
  });

  testWidgets('room list shows total price for nights', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RoomListScreen(guestName: 'Ali', guests: 6, nights: 2),
      ),
    );
    // Mulu Suite: RM 550 x 2 nights
    expect(find.text('RM 1100.00'), findsOneWidget);
  });

  testWidgets('tapping a room shows a SnackBar', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RoomListScreen(guestName: 'Ali', guests: 4, nights: 3),
      ),
    );
    await tester.tap(find.text('Borneo Family'));
    await tester.pump();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(
      find.text('Selected Borneo Family - total RM 960.00'),
      findsOneWidget,
    );
  });
}
