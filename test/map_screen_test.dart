import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/screens/hotel_map_screen.dart';
import 'package:hotel_reservation_app/services/geo.dart';
import 'package:hotel_reservation_app/services/location_service.dart';

import 'helpers.dart';

Future<TestScope> pumpMap(
  WidgetTester tester, {
  LocationResult? location,
}) async {
  final scope = TestScope(
    auth: signedInAuth(),
    db: await seededFirestore(),
    location: location == null ? null : FakeLocation(location),
  );
  await scope.pump(tester, const HotelMapScreen(showTiles: false));
  await tester.pumpAndSettle();
  return scope;
}

void main() {
  testWidgets('map starts centred on FCSIT with hotel markers', (tester) async {
    await pumpMap(tester);
    final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
    expect(map.options.initialCenter, fcsitLocation);
    expect(find.byKey(const Key('fcsitMarker')), findsOneWidget);
    expect(find.byKey(const Key('hotel-goodstay')), findsOneWidget);
    expect(find.byIcon(Icons.location_on), findsNWidgets(5));
  });

  testWidgets('every map button has a tooltip', (tester) async {
    await pumpMap(tester);
    for (final tip in [
      'Locate me',
      'Nearest hotel',
      'Back to FCSIT',
      'Zoom in',
      'Zoom out',
    ]) {
      expect(find.byTooltip(tip), findsOneWidget);
    }
  });

  testWidgets('Locate me shows the user marker', (tester) async {
    await pumpMap(tester);
    await tester.tap(find.byKey(const Key('locateButton')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('meMarker')), findsOneWidget);
    expect(find.text('You are here.'), findsOneWidget);
  });

  testWidgets('Nearest hotel names the closest hotel', (tester) async {
    await pumpMap(tester);
    await tester.tap(find.byKey(const Key('locateButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nearestButton')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nearest hotel: GoodStay'), findsOneWidget);
  });

  testWidgets('Nearest hotel message shows the price per night (#1)', (
    tester,
  ) async {
    await pumpMap(tester);
    await tester.tap(find.byKey(const Key('nearestButton')));
    await tester.pumpAndSettle();
    expect(find.textContaining('RM 85 / night'), findsOneWidget);
  });

  testWidgets('Nearest hotel locates first if needed', (tester) async {
    await pumpMap(tester);
    await tester.tap(find.byKey(const Key('nearestButton')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nearest hotel: GoodStay'), findsOneWidget);
  });

  testWidgets('denied permission shows a message', (tester) async {
    await pumpMap(
      tester,
      location: const LocationResult.failed(LocationProblem.denied),
    );
    await tester.tap(find.byKey(const Key('locateButton')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Location permission denied'), findsOneWidget);
    expect(find.byKey(const Key('meMarker')), findsNothing);
  });

  testWidgets('zoom and FCSIT buttons move the camera', (tester) async {
    await pumpMap(tester);
    await tester.tap(find.byKey(const Key('zoomInButton')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('zoomOutButton')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('fcsitButton')));
    await tester.pumpAndSettle();
    expect(find.text('Centred on FCSIT, UNIMAS'), findsOneWidget);
  });
}
