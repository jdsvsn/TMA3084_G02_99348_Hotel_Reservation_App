import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../models/room.dart';
import '../theme.dart';
import '../widgets/gradient_header.dart';
import '../widgets/room_card.dart';
import '../widgets/staggered_entry.dart';
import 'booking_summary_screen.dart';

class RoomListScreen extends StatefulWidget {
  final String guestName;
  final int guests;
  final int nights;
  final List<Room> rooms;

  const RoomListScreen({
    super.key,
    required this.guestName,
    required this.guests,
    required this.nights,
    this.rooms = sampleRooms,
  });

  @override
  State<RoomListScreen> createState() => _RoomListScreenState();
}

class _RoomListScreenState extends State<RoomListScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _listController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  String get guestName => widget.guestName;
  int get guests => widget.guests;
  int get nights => widget.nights;

  @override
  void dispose() {
    _listController.dispose();
    super.dispose();
  }

  void _onRoomTap(BuildContext context, Room room) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Selected ${room.name} - total '
            '${Room.formatRM(Booking.totalFor(room, nights))}',
          ),
        ),
      );
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BookingSummaryScreen(
          booking: Booking(
            guestName: guestName,
            room: room,
            guests: guests,
            nights: nights,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final available = Room.filterByGuests(widget.rooms, guests);

    return Scaffold(
      appBar: AppBar(title: const Text('Available Rooms')),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Hero(
                  tag: hotelLogoHeroTag,
                  child: Container(
                    key: const Key('roomListLogo'),
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      gradient: AppColors.headerGradient,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.apartment_rounded,
                      color: AppColors.gold,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Hi $guestName - $guests guest(s), $nights night(s)',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.navy,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: available.isEmpty
                ? const Center(child: Text('No rooms available'))
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: available.length,
                    itemBuilder: (context, index) {
                      final room = available[index];
                      return StaggeredEntry(
                        parent: _listController,
                        index: index,
                        count: available.length,
                        child: RoomCard(
                          room: room,
                          nights: nights,
                          onTap: () => _onRoomTap(context, room),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
