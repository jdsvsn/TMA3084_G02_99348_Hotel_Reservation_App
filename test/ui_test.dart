import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/main.dart';
import 'package:hotel_reservation_app/models/room.dart';
import 'package:hotel_reservation_app/screens/room_list_screen.dart';
import 'package:hotel_reservation_app/theme.dart';
import 'package:hotel_reservation_app/widgets/animated_search_button.dart';
import 'package:hotel_reservation_app/widgets/gradient_header.dart';
import 'package:hotel_reservation_app/widgets/room_card.dart';
import 'package:hotel_reservation_app/widgets/staggered_entry.dart';

Widget _wrap(Widget child) => MaterialApp(theme: buildAppTheme(), home: child);

void main() {
  group('Theme', () {
    test('uses Poppins font and brand colours', () {
      final theme = buildAppTheme();
      expect(theme.textTheme.bodyMedium?.fontFamily, 'Poppins');
      expect(theme.colorScheme.primary, AppColors.navy);
      expect(theme.colorScheme.secondary, AppColors.coral);
      expect(theme.scaffoldBackgroundColor, AppColors.background);
      expect(theme.appBarTheme.backgroundColor, AppColors.navy);
    });

    testWidgets('app uses the custom theme', (tester) async {
      await tester.pumpWidget(const HotelReservationApp());
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.theme?.colorScheme.primary, AppColors.navy);
    });
  });

  group('GradientHeader', () {
    testWidgets('form shows gradient header with title', (tester) async {
      await tester.pumpWidget(const HotelReservationApp());
      expect(find.byType(GradientHeader), findsOneWidget);
      expect(find.text('Borneo Stays'), findsOneWidget);

      final container = tester.widget<Container>(
        find.byKey(const Key('gradientHeader')),
      );
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.gradient, AppColors.headerGradient);
    });
  });

  group('RoomCard', () {
    test('iconForRoomType maps each type', () {
      expect(iconForRoomType('Single'), Icons.single_bed_rounded);
      expect(iconForRoomType('Double'), Icons.king_bed_rounded);
      expect(iconForRoomType('Twin'), Icons.bed_rounded);
      expect(iconForRoomType('Family'), Icons.family_restroom_rounded);
      expect(iconForRoomType('Suite'), Icons.villa_rounded);
      expect(iconForRoomType('Penthouse'), Icons.hotel_rounded);
    });

    testWidgets('shows icon, capacity and price chips', (tester) async {
      var tapped = false;
      const room = Room(
        name: 'Test Suite',
        type: 'Suite',
        capacity: 4,
        pricePerNight: 250,
      );
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: RoomCard(room: room, nights: 2, onTap: () => tapped = true),
          ),
        ),
      );

      expect(find.byIcon(Icons.villa_rounded), findsOneWidget);
      expect(find.text('Suite - up to 4 guest(s)'), findsOneWidget);
      expect(find.text('RM 250.00 / night'), findsOneWidget);
      expect(find.byKey(const Key('totalChip-Test Suite')), findsOneWidget);
      expect(find.text('RM 500.00'), findsOneWidget);

      await tester.tap(find.byType(RoomCard));
      expect(tapped, isTrue);
    });
  });

  group('StaggeredEntry', () {
    test('later items start later', () {
      final first = StaggeredEntry.intervalFor(0, 5);
      final last = StaggeredEntry.intervalFor(4, 5);
      expect(first.begin, 0);
      expect(last.begin, greaterThan(first.begin));
      expect(last.end, closeTo(1.0, 1e-9));
    });

    test('single item uses the full animation', () {
      final only = StaggeredEntry.intervalFor(0, 1);
      expect(only.begin, 0);
      expect(only.end, 1);
    });

    testWidgets('room list items fade in', (tester) async {
      // Tall viewport so the lazy ListView builds every room.
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _wrap(const RoomListScreen(guestName: 'Ali', guests: 1, nights: 1)),
      );

      FadeTransition lastFade() => tester.widget<FadeTransition>(
        find
            .descendant(
              of: find.byType(StaggeredEntry).last,
              matching: find.byType(FadeTransition),
            )
            .first,
      );

      expect(lastFade().opacity.value, lessThan(1.0));
      await tester.pumpAndSettle();
      expect(lastFade().opacity.value, 1.0);
      expect(find.byType(StaggeredEntry), findsNWidgets(sampleRooms.length));
    });
  });

  group('AnimatedSearchButton', () {
    testWidgets('scales down while pressed and back on release', (
      tester,
    ) async {
      var pressed = 0;
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: Center(
              child: AnimatedSearchButton(onPressed: () => pressed++),
            ),
          ),
        ),
      );

      double scale() => tester
          .widget<AnimatedScale>(find.byKey(const Key('searchButtonScale')))
          .scale;

      expect(scale(), 1.0);
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('searchButton'))),
      );
      await tester.pump();
      expect(scale(), 0.94);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(scale(), 1.0);
      expect(pressed, 1);
    });

    testWidgets('cancelled press resets scale', (tester) async {
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: Center(child: AnimatedSearchButton(onPressed: () {})),
          ),
        ),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('searchButton'))),
      );
      await tester.pump();
      await gesture.cancel();
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<AnimatedScale>(find.byKey(const Key('searchButtonScale')))
            .scale,
        1.0,
      );
    });
  });

  group('Hero', () {
    testWidgets('logo Hero exists on both screens and flies between them', (
      tester,
    ) async {
      await tester.pumpWidget(const HotelReservationApp());
      expect(find.byType(Hero), findsOneWidget);
      expect(tester.widget<Hero>(find.byType(Hero)).tag, hotelLogoHeroTag);

      await tester.enterText(find.byKey(const Key('nameField')), 'Ali Ahmad');
      await tester.enterText(
        find.byKey(const Key('emailField')),
        'ali@example.com',
      );
      await tester.enterText(find.byKey(const Key('guestsField')), '2');
      await tester.enterText(find.byKey(const Key('nightsField')), '1');
      await tester.ensureVisible(find.byKey(const Key('searchButton')));
      await tester.tap(find.byKey(const Key('searchButton')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('roomListLogo')), findsOneWidget);
      expect(tester.widget<Hero>(find.byType(Hero)).tag, hotelLogoHeroTag);
    });
  });

  group('Room list edge cases', () {
    testWidgets('shows message when no room fits', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const RoomListScreen(
            guestName: 'Ali',
            guests: 3,
            nights: 1,
            rooms: [
              Room(
                name: 'Tiny',
                type: 'Single',
                capacity: 1,
                pricePerNight: 90,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('No rooms available'), findsOneWidget);
    });
  });

  group('Form validation messages', () {
    testWidgets('shows specific errors for invalid input', (tester) async {
      await tester.pumpWidget(const HotelReservationApp());
      await tester.enterText(find.byKey(const Key('nameField')), 'Al');
      await tester.enterText(find.byKey(const Key('emailField')), 'bad@');
      await tester.enterText(find.byKey(const Key('guestsField')), '9');
      await tester.enterText(find.byKey(const Key('nightsField')), '40');
      await tester.ensureVisible(find.byKey(const Key('searchButton')));
      await tester.tap(find.byKey(const Key('searchButton')));
      await tester.pumpAndSettle();

      expect(find.text('Name must be at least 3 characters'), findsOneWidget);
      expect(find.text('Please enter a valid email'), findsOneWidget);
      expect(find.text('Guests must be between 1 and 6'), findsOneWidget);
      expect(find.text('Nights must be between 1 and 30'), findsOneWidget);
      expect(find.byType(RoomListScreen), findsNothing);
    });
  });
}
