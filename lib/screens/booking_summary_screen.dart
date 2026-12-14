import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../models/room.dart';
import '../services/app_scope.dart';
import '../theme.dart';

class BookingSummaryScreen extends StatelessWidget {
  final Booking booking;

  const BookingSummaryScreen({super.key, required this.booking});

  Future<void> _confirm(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final scope = AppScope.maybeOf(context);
    final user = scope?.auth.currentUser;
    var saved = '';
    if (scope != null && user != null) {
      try {
        await scope.hotels.addReservation(
          userId: user.uid,
          userEmail: user.email ?? '',
          booking: booking,
        );
        saved = ' (saved)';
      } catch (e) {
        saved = ' (could not save: check your connection)';
      }
    }
    navigator.popUntil((route) => route.isFirst);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Booking confirmed for ${booking.guestName} - total '
            '${Room.formatRM(booking.total)}$saved',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final room = booking.room;

    return Scaffold(
      appBar: AppBar(title: const Text('Booking Summary')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionCard(
            title: 'Your stay',
            children: [
              _SummaryRow(
                label: 'Guest',
                value: booking.guestName,
                valueKey: const Key('summaryGuest'),
              ),
              _SummaryRow(
                label: 'Room',
                value: '${room.name} (${room.type})',
                valueKey: const Key('summaryRoom'),
              ),
              _SummaryRow(
                label: 'Guests',
                value: '${booking.guests}',
                valueKey: const Key('summaryGuests'),
              ),
              _SummaryRow(
                label: 'Nights',
                value: '${booking.nights}',
                valueKey: const Key('summaryNights'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _SectionCard(
            title: 'Price',
            children: [
              _SummaryRow(
                label: 'Price per night',
                value: Room.formatRM(room.pricePerNight),
                valueKey: const Key('summaryPricePerNight'),
              ),
              _SummaryRow(
                label: 'Subtotal',
                value: Room.formatRM(booking.subtotal),
                valueKey: const Key('summarySubtotal'),
              ),
              if (booking.hasDiscount)
                _SummaryRow(
                  label: 'Long-stay discount (${Booking.discountPercent}%)',
                  value: '- ${Room.formatRM(booking.discount)}',
                  valueKey: const Key('summaryDiscount'),
                  color: AppColors.coral,
                ),
              const Divider(height: 24),
              _SummaryRow(
                label: 'Total',
                value: Room.formatRM(booking.total),
                valueKey: const Key('summaryTotal'),
                emphasize: true,
              ),
            ],
          ),
          if (!booking.hasDiscount) ...[
            const SizedBox(height: 12),
            Text(
              'Stay ${Booking.discountMinNights} nights or more to get '
              '${Booking.discountPercent}% off',
              key: const Key('discountHint'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.indigo),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton.icon(
            key: const Key('confirmButton'),
            onPressed: () => _confirm(context),
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('Confirm Booking'),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Key valueKey;
  final bool emphasize;
  final Color? color;

  const _SummaryRow({
    required this.label,
    required this.value,
    required this.valueKey,
    this.emphasize = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: emphasize ? 18 : 14,
      fontWeight: emphasize ? FontWeight.w700 : FontWeight.w400,
      color: color ?? AppColors.navy,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, key: valueKey, style: style),
        ],
      ),
    );
  }
}
