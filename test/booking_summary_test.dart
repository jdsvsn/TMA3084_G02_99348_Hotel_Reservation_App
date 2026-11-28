import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/main.dart';
import 'package:hotel_reservation_app/models/booking.dart';
import 'package:hotel_reservation_app/models/room.dart';
import 'package:hotel_reservation_app/screens/booking_form_screen.dart';
import 'package:hotel_reservation_app/screens/booking_summary_screen.dart';
import 'package:hotel_reservation_app/screens/room_list_screen.dart';
import 'package:hotel_reservation_app/theme.dart';

const deluxe = Room(
  name: 'Rajang Deluxe',
  type: 'Double',
  capacity: 2,
  pricePerNight: 180,
);

String textOf(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(Key(key))).data!;

Future<void> pumpSummary(WidgetTester tester, {required int nights}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      home: BookingSummaryScreen(
        booking: Booking(
          guestName: 'Ali',
          room: deluxe,
          guests: 2,
          nights: nights,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('REQ-12 AC1: tapping a room opens the booking summary', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const RoomListScreen(guestName: 'Ali', guests: 2, nights: 3),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rajang Deluxe'));
    await tester.pumpAndSettle();

    expect(find.byType(BookingSummaryScreen), findsOneWidget);
    expect(find.text('Booking Summary'), findsOneWidget);
    expect(textOf(tester, 'summaryGuest'), 'Ali');
    expect(textOf(tester, 'summaryRoom'), 'Rajang Deluxe (Double)');
    expect(textOf(tester, 'summaryGuests'), '2');
    expect(textOf(tester, 'summaryNights'), '3');
    // Lab 6.1 behaviour kept: SnackBar still shown on tap.
    expect(
      find.text('Selected Rajang Deluxe - total RM 540.00'),
      findsOneWidget,
    );
  });

  testWidgets('REQ-12 AC2: shows price per night and subtotal', (tester) async {
    await pumpSummary(tester, nights: 3);
    expect(textOf(tester, 'summaryPricePerNight'), 'RM 180.00');
    expect(textOf(tester, 'summarySubtotal'), 'RM 540.00');
  });

  testWidgets('REQ-12 AC3: 7 nights shows 10% discount and reduced total', (
    tester,
  ) async {
    await pumpSummary(tester, nights: 7);
    expect(textOf(tester, 'summarySubtotal'), 'RM 1260.00');
    expect(find.text('Long-stay discount (10%)'), findsOneWidget);
    expect(textOf(tester, 'summaryDiscount'), '- RM 126.00');
    expect(textOf(tester, 'summaryTotal'), 'RM 1134.00');
    expect(find.byKey(const Key('discountHint')), findsNothing);
  });

  testWidgets('REQ-12 AC3: room list and SnackBar use the discounted total', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const RoomListScreen(guestName: 'Ali', guests: 2, nights: 7),
      ),
    );
    await tester.pumpAndSettle();

    // Rajang Deluxe: RM 180 x 7 = RM 1260.00, minus 10% = RM 1134.00
    expect(find.byKey(const Key('discountChip-Rajang Deluxe')), findsOneWidget);
    // Check inside this room's chip only: Santubong Twin's discounted
    // total (RM 1400 - 10%) is also RM 1260.00, so a screen-wide search
    // for "RM 1260.00" is not a valid check.
    final deluxeTotal = find.byKey(const Key('totalChip-Rajang Deluxe'));
    expect(
      find.descendant(of: deluxeTotal, matching: find.text('RM 1134.00')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: deluxeTotal, matching: find.text('RM 1260.00')),
      findsNothing,
    );

    await tester.tap(find.text('Rajang Deluxe'));
    await tester.pump();
    expect(
      find.text('Selected Rajang Deluxe - total RM 1134.00'),
      findsOneWidget,
    );
  });

  testWidgets('REQ-12 AC4: room list shows no discount chip under 7 nights', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const RoomListScreen(guestName: 'Ali', guests: 2, nights: 6),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('discountChip-Rajang Deluxe')), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const Key('totalChip-Rajang Deluxe')),
        matching: find.text('RM 1080.00'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('REQ-12 AC4: 6 nights shows no discount and a hint', (
    tester,
  ) async {
    await pumpSummary(tester, nights: 6);
    expect(find.byKey(const Key('summaryDiscount')), findsNothing);
    expect(find.text('Long-stay discount (10%)'), findsNothing);
    expect(textOf(tester, 'summarySubtotal'), 'RM 1080.00');
    expect(textOf(tester, 'summaryTotal'), 'RM 1080.00');
    expect(
      textOf(tester, 'discountHint'),
      'Stay 7 nights or more to get 10% off',
    );
  });

  testWidgets('REQ-12 AC5: confirm shows SnackBar and returns to the form', (
    tester,
  ) async {
    await tester.pumpWidget(const HotelReservationApp());
    await tester.enterText(find.byKey(const Key('nameField')), 'Ali Ahmad');
    await tester.enterText(
      find.byKey(const Key('emailField')),
      'ali@example.com',
    );
    await tester.enterText(find.byKey(const Key('guestsField')), '2');
    await tester.enterText(find.byKey(const Key('nightsField')), '7');
    await tester.ensureVisible(find.byKey(const Key('searchButton')));
    await tester.tap(find.byKey(const Key('searchButton')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Rajang Deluxe'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('confirmButton')));
    await tester.tap(find.byKey(const Key('confirmButton')));
    await tester.pumpAndSettle();

    expect(find.byType(BookingSummaryScreen), findsNothing);
    expect(find.byType(RoomListScreen), findsNothing);
    expect(find.byType(BookingFormScreen), findsOneWidget);
    expect(
      find.text('Booking confirmed for Ali Ahmad - total RM 1134.00'),
      findsOneWidget,
    );
  });
}
