/// A hotel room available for booking.
class Room {
  final String name;
  final String type;
  final int capacity;
  final double pricePerNight;

  const Room({
    required this.name,
    required this.type,
    required this.capacity,
    required this.pricePerNight,
  });

  double totalFor(int nights) => pricePerNight * nights;

  static String formatRM(double amount) => 'RM ${amount.toStringAsFixed(2)}';

  /// Rooms that can fit [guests] people.
  static List<Room> filterByGuests(List<Room> rooms, int guests) =>
      rooms.where((r) => r.capacity >= guests).toList();
}

const List<Room> sampleRooms = [
  Room(
    name: 'Kenyalang Single',
    type: 'Single',
    capacity: 1,
    pricePerNight: 120,
  ),
  Room(name: 'Rajang Deluxe', type: 'Double', capacity: 2, pricePerNight: 180),
  Room(name: 'Santubong Twin', type: 'Twin', capacity: 2, pricePerNight: 200),
  Room(name: 'Borneo Family', type: 'Family', capacity: 4, pricePerNight: 320),
  Room(name: 'Mulu Suite', type: 'Suite', capacity: 6, pricePerNight: 550),
];
