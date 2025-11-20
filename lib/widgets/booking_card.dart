// Reusable booking card (affordability, trust, coordination)

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:belajarhub/models/booking_model.dart';

class BookingCard extends StatelessWidget {
  final BookingModel booking;
  final VoidCallback? onTap;
  final VoidCallback? onAction;

  const BookingCard({
    super.key,
    required this.booking,
    this.onTap,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('EEE, MMM d • HH:mm');
    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(booking.subject),
        subtitle: Text('${df.format(booking.date)}\nStatus: ${booking.status}'),
        isThreeLine: true,
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('RM ${booking.price.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w700)),
            if (onAction != null)
              IconButton(onPressed: onAction, icon: const Icon(Icons.chevron_right)),
          ],
        ),
      ),
    );
  }
}
