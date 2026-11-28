import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../models/room.dart';
import '../theme.dart';

/// Icon shown for each room type.
IconData iconForRoomType(String type) {
  switch (type) {
    case 'Single':
      return Icons.single_bed_rounded;
    case 'Double':
      return Icons.king_bed_rounded;
    case 'Twin':
      return Icons.bed_rounded;
    case 'Family':
      return Icons.family_restroom_rounded;
    case 'Suite':
      return Icons.villa_rounded;
    default:
      return Icons.hotel_rounded;
  }
}

/// A room card with a type icon, capacity info and price chips.
class RoomCard extends StatelessWidget {
  final Room room;
  final int nights;
  final VoidCallback? onTap;

  const RoomCard({
    super.key,
    required this.room,
    required this.nights,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 3,
      shadowColor: Colors.black12,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: AppColors.headerGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  iconForRoomType(room.type),
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      room.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.people_alt_outlined,
                          size: 16,
                          color: AppColors.indigo,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${room.type} - up to ${room.capacity} guest(s)',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _PriceChip(
                          label: '${Room.formatRM(room.pricePerNight)} / night',
                          background: AppColors.gold.withValues(alpha: 0.25),
                          foreground: AppColors.navy,
                        ),
                        _PriceChip(
                          key: Key('totalChip-${room.name}'),
                          label: Room.formatRM(Booking.totalFor(room, nights)),
                          background: AppColors.coral,
                          foreground: Colors.white,
                          icon: Icons.payments_outlined,
                        ),
                        if (Booking.qualifiesForDiscount(nights))
                          _PriceChip(
                            key: Key('discountChip-${room.name}'),
                            label: '${Booking.discountPercent}% off',
                            background: AppColors.navy,
                            foreground: AppColors.gold,
                            icon: Icons.local_offer_outlined,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.indigo),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriceChip extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;

  const _PriceChip({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}
