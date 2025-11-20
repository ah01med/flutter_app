import 'package:belajarhub/models/booking_model.dart';
import 'package:belajarhub/services/booking_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:belajarhub/utils/constants.dart';
import 'package:belajarhub/utils/theme.dart';

class TutorBookingsScreen extends StatelessWidget {
  const TutorBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please sign in to view bookings.')),
      );
    }

    final tutorId = user.uid;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: colorMainSkyBlue,
          title: const Text('My Bookings'),
          centerTitle: true,
          bottom: const TabBar(
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            tabs: [
              Tab(text: 'Upcoming'),
              Tab(text: 'Past'),
            ],
          ),
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [gradientStart, gradientMiddle, gradientEnd],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: TabBarView(
            children: [
              _BookingsList(
                stream: BookingService.instance.getUpcomingBookings(tutorId),
                emptyMessage: 'No upcoming bookings.',
              ),
              _BookingsList(
                stream: BookingService.instance.getPastBookings(tutorId),
                emptyMessage: 'No past bookings yet.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookingsList extends StatelessWidget {
  const _BookingsList({
    required this.stream,
    required this.emptyMessage,
  });

  final Stream<List<BookingModel>> stream;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('EEE, MMM d • HH:mm');
    final currentTutorUid = FirebaseAuth.instance.currentUser?.uid;

    if (currentTutorUid == null) {
      return const Center(child: Text('Please sign in to view bookings.'));
    }

    return StreamBuilder<List<BookingModel>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final bookings = snapshot.data ?? [];
        if (bookings.isEmpty) {
          return Center(child: Text(emptyMessage));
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
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          booking.subject,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: colorDarkGray,
                                  ),
                        ),
                      ),
                      Text(
                        'RM ${booking.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: colorMainSkyBlue,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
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
                      const Icon(Icons.info_outline,
                          size: 18, color: colorLightBlue),
                      const SizedBox(width: 6),
                      Text(
                        'Status: ${booking.status}',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: colorLightBlue),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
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
                      TextButton(
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            routeReportForm,
                            arguments: {
                              'bookingId': booking.id,
                              'raisedById': currentTutorUid,
                              'againstUserId': booking.learnerId,
                            },
                          );
                        },
                        child: const Text(
                          'Report Learner',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
