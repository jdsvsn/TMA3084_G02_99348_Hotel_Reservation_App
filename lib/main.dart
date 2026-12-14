import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/auth_screen.dart';
import 'screens/booking_form_screen.dart';
import 'screens/home_shell.dart';
import 'services/ai_service.dart';
import 'services/app_scope.dart';
import 'services/hotel_repository.dart';
import 'services/location_service.dart';
import 'theme.dart';

/// Optional App Check debug token, passed with --dart-define (never in git).
const _appCheckDebugToken = String.fromEnvironment('APP_CHECK_DEBUG_TOKEN');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseAppCheck.instance.activate(
    providerAndroid: kReleaseMode
        ? const AndroidPlayIntegrityProvider()
        : AndroidDebugProvider(
            debugToken: _appCheckDebugToken.isEmpty
                ? null
                : _appCheckDebugToken,
          ),
  );
  runApp(
    AppScope(
      auth: FirebaseAuth.instance,
      hotels: HotelRepository(FirebaseFirestore.instance),
      ai: GeminiAiService(),
      location: GeolocatorLocationService(),
      child: const HotelReservationApp(home: AuthGate()),
    ),
  );
}

class HotelReservationApp extends StatelessWidget {
  final Widget home;

  const HotelReservationApp({super.key, this.home = const BookingFormScreen()});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hotel Reservation App',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: home,
    );
  }
}

/// Shows the sign-in screen until Firebase Auth has a user.
class AuthGate extends StatelessWidget {
  final bool showMapTiles;

  const AuthGate({super.key, this.showMapTiles = true});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AppScope.of(context).auth.authStateChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return snap.data == null
            ? const AuthScreen()
            : HomeShell(showMapTiles: showMapTiles);
      },
    );
  }
}
