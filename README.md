# Borneo Stays – Hotel Reservation App

[![CI](https://github.com/jdsvsn/TMA3084_G02_99348_Hotel_Reservation_App/actions/workflows/ci.yml/badge.svg)](https://github.com/jdsvsn/TMA3084_G02_99348_Hotel_Reservation_App/actions/workflows/ci.yml)

A Flutter hotel reservation app built for TMA3084 Lab 06.

The guest fills in a validated booking form (full name, email, number of guests 1–6, number of nights 1–30) and taps **Search Rooms**. The app then lists the rooms that can fit the party, showing each room's type, capacity, price per night in RM and the total for the stay. Tapping a room confirms the selection with a SnackBar.

## Features

- Custom navy / coral / gold theme with the bundled Poppins font
- Curved gradient header and floating form card
- Room cards with type icons and price chips
- Animations: staggered fade/slide-in room list, press-scale Search button, Hero logo transition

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

CI runs on every push: `flutter pub get`, `flutter analyze` and `flutter test --coverage`, and it uploads `coverage/lcov.info` as the `coverage-report` artifact.

Poppins font © The Poppins Project Authors, licensed under the SIL Open Font License 1.1 (`assets/fonts/OFL.txt`).
