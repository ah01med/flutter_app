import 'package:belajarhub/models/booking_model.dart';
import 'package:belajarhub/services/booking_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:belajarhub/utils/constants.dart';
import 'package:belajarhub/utils/theme.dart';

class TutorRequestsScreen extends StatelessWidget {
  const TutorRequestsScreen({super.key});

  Future<void> _handleAccept(BuildContext context, BookingModel booking) async {
    try {
      await BookingService.instance.acceptBooking(booking.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Booking accepted.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to accept booking: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _handleDecline(
      BuildContext context, BookingModel booking) async {
    try {
      await BookingService.instance.declineBooking(booking.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Booking declined.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to decline booking: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please sign in to view booking requests.')),
      );
    }

    final tutorId = user.uid;
    final dateFormat = DateFormat('EEE, MMM d • HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Requests'),
        backgroundColor: colorMainSkyBlue,
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [gradientStart, gradientMiddle, gradientEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: StreamBuilder<List<BookingModel>>(
          stream: BookingService.instance.getPendingRequests(tutorId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                  child: Text('Error loading requests: ${snapshot.error}'));
            }

            final bookings = snapshot.data ?? [];
            if (bookings.isEmpty) {
              return const Center(
                  child: Text('No pending requests.',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600)));
            }

            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: bookings.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final booking = bookings[index];
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.subject,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: colorDarkGray,
                                ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.access_time,
                              size: 18, color: colorLightBlue),
                          const SizedBox(width: 6),
                          Text(
                            dateFormat.format(booking.date),
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: colorLightBlue),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.attach_money,
                              size: 18, color: colorMainSkyBlue),
                          const SizedBox(width: 6),
                          Text(
                            'RM ${booking.price.toStringAsFixed(2)}',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: colorMainSkyBlue),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _handleAccept(context, booking),
                              icon:
                                  const Icon(Icons.check, color: Colors.white),
                              label: const Text('Accept'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colorLightGreen,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _handleDecline(context, booking),
                              icon:
                                  const Icon(Icons.close, color: colorLightRed),
                              label: const Text('Decline'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: colorLightRed,
                                side: const BorderSide(
                                    color: colorLightRed, width: 1.4),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              routeChatScreen,
                              arguments: {
                                'bookingId': booking.id,
                                'tutorId': booking.tutorId,
                                'learnerId': booking.learnerId,
                              },
                            );
                          },
                          child: const Text(
                            'Open Chat',
                            style: TextStyle(
                              color: Colors.blue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
