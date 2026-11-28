import 'package:flutter/material.dart';

import '../models/room.dart';

class RoomListScreen extends StatelessWidget {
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

  void _onRoomTap(BuildContext context, Room room) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Selected ${room.name} - total '
            '${Room.formatRM(room.totalFor(nights))}',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final available = Room.filterByGuests(rooms, guests);

    return Scaffold(
      appBar: AppBar(title: const Text('Available Rooms')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Hi $guestName - $guests guest(s), $nights night(s)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Expanded(
            child: available.isEmpty
                ? const Center(child: Text('No rooms available'))
                : ListView.builder(
                    itemCount: available.length,
                    itemBuilder: (context, index) {
                      final room = available[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        child: ListTile(
                          leading: const Icon(Icons.hotel),
                          title: Text(room.name),
                          subtitle: Text(
                            '${room.type} - up to ${room.capacity} guest(s)\n'
                            '${Room.formatRM(room.pricePerNight)} / night',
                          ),
                          isThreeLine: true,
                          trailing: Text(
                            Room.formatRM(room.totalFor(nights)),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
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
