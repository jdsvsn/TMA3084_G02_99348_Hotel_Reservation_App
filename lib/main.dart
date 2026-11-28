import 'package:flutter/material.dart';

import 'screens/booking_form_screen.dart';
import 'theme.dart';

void main() {
  runApp(const HotelReservationApp());
}

class HotelReservationApp extends StatelessWidget {
  const HotelReservationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hotel Reservation App',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const BookingFormScreen(),
    );
  }
}
