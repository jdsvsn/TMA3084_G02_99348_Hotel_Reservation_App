# Borneo Stays – Hotel Reservation App

[![CI](https://github.com/jdsvsn/TMA3084_G02_99348_Hotel_Reservation_App/actions/workflows/test.yml/badge.svg)](https://github.com/jdsvsn/TMA3084_G02_99348_Hotel_Reservation_App/actions/workflows/test.yml)

A Flutter hotel reservation app built for TMA3084 Lab 06, extended in Lab 07 (Firebase and Cloud AI) and Lab 08 (GPS, map, testing and release).

The guest fills in a validated booking form (full name, email, number of guests 1–6, number of nights 1–30) and taps **Search Rooms**. The app then lists the rooms that can fit the party, showing each room's type, capacity, price per night in RM and the total for the stay. Tapping a room confirms the selection with a SnackBar.

## Features

- Custom navy / coral / gold theme with the bundled Poppins font
- Curved gradient header and floating form card
- Room cards with type icons and price chips
- Animations: staggered fade/slide-in room list, press-scale Search button, Hero logo transition

## Lab 07 and Lab 08

- **Firebase** project `hotel-reservation-99348`: email/password sign-up (Auth), `hotels` and `reservations` in Firestore with security rules (`firestore.rules`)
- **Ask Gemini** tab through Firebase AI Logic; no AI key is stored in the app, and App Check protects the endpoint
- **Map** tab: OpenStreetMap centred on FCSIT, UNIMAS, hotel markers from Firestore, *Locate me* and *Nearest hotel* with GPS
- **Quality**: `bash tool/quality_check.sh` runs format, analyze, tests, the 60% coverage gate and a secret scan
- **Release**: pushing a `v*` tag runs the `release` workflow, which builds a signed APK and AAB and attaches them to a GitHub release

Secrets stay out of git: `android/key.properties`, `*.jks`, `.env` and `dart_defines.local.json` are ignored, and the signing key reaches CI only as repository secrets.

## Project structure

```
lib/
  main.dart                     App entry point
  theme.dart                    Colours and ThemeData
  validators.dart               Form field validators
  models/room.dart              Room model, filtering and sample data
  screens/booking_form_screen.dart
  screens/room_list_screen.dart
  widgets/                      Gradient header, room card, animations
test/                           Unit and widget tests
```

## Running

```bash
flutter pub get
flutter run
flutter analyze
flutter test --coverage
```

The `test` workflow runs the five-point quality check on every push and pull request and uploads `coverage/lcov.info` as the `coverage-report` artifact.

Poppins font © The Poppins Project Authors, licensed under the SIL Open Font License 1.1 (`assets/fonts/OFL.txt`).
