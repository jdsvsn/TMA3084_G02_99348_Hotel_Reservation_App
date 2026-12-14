import 'package:flutter/material.dart';

import 'account_screen.dart';
import 'ask_gemini_screen.dart';
import 'booking_form_screen.dart';
import 'hotel_map_screen.dart';

/// Bottom navigation for a signed-in guest.
class HomeShell extends StatefulWidget {
  final bool showMapTiles;

  const HomeShell({super.key, this.showMapTiles = true});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const BookingFormScreen(),
      HotelMapScreen(showTiles: widget.showMapTiles),
      const AskGeminiScreen(),
      const AccountScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.hotel), label: 'Book'),
          NavigationDestination(icon: Icon(Icons.map_outlined), label: 'Map'),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome),
            label: 'Ask Gemini',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}
