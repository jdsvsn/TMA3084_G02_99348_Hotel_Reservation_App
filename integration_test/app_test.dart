import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/main.dart';
import 'package:hotel_reservation_app/screens/booking_summary_screen.dart';
import 'package:hotel_reservation_app/screens/room_list_screen.dart';
import 'package:integration_test/integration_test.dart';

/// Runs on a real emulator: the full booking journey from form to summary.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('guest books a long stay and gets the discount', (tester) async {
    await tester.pumpWidget(const HotelReservationApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('searchButton')));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your full name'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('nameField')), 'Ali Ahmad');
    await tester.enterText(
      find.byKey(const Key('emailField')),
      'ali@example.com',
    );
    await tester.enterText(find.byKey(const Key('guestsField')), '2');
    await tester.enterText(find.byKey(const Key('nightsField')), '7');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('searchButton')));
    await tester.pumpAndSettle();
    expect(find.byType(RoomListScreen), findsOneWidget);

    await tester.tap(find.text('Rajang Deluxe'));
    await tester.pumpAndSettle();
    expect(find.byType(BookingSummaryScreen), findsOneWidget);
    // RM 180 x 7 = RM 1260, minus 10% long-stay discount = RM 1134
    expect(find.text('RM 1134.00'), findsOneWidget);

    await tester.tap(find.byKey(const Key('confirmButton')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Booking confirmed for Ali Ahmad'),
      findsOneWidget,
    );
  });
}
