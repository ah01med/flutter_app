import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:belajarhub/models/booking_model.dart';
import 'package:belajarhub/services/firestore_service.dart';
import 'package:belajarhub/utils/constants.dart';
import 'package:belajarhub/utils/theme.dart';

class LearnerUpcomingSessionsScreen extends StatelessWidget {
  const LearnerUpcomingSessionsScreen({super.key});

  bool _isUpcoming(BookingModel booking) {
    final now = DateTime.now();

    // booking.date is already a DateTime in your BookingModel
    final sessionDate = booking.date;

    return sessionDate.isAfter(now) &&
        booking.status.toLowerCase() != "cancelled" &&
        booking.status.toLowerCase() != "completed" &&
        booking.status.toLowerCase() != "rejected";
  }



  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Upcoming Sessions"),
        backgroundColor: gradientStart,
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
          // 🔥 Use unindexed fetch
          stream: FirestoreService().streamUserBookings(uid, ignoreOrdering: true),

          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData) {
              return const Center(child: Text("No sessions found", style: TextStyle(color: Colors.white)));
            }

            final allBookings = snapshot.data!;

            final upcoming = allBookings.where(_isUpcoming).toList();

// Sort them here INSIDE the declaration block
            upcoming.sort((a, b) => a.date.compareTo(b.date));

            if (upcoming.isEmpty) {
              return const Center(
                child: Text(
                  "No upcoming sessions yet.",
                  style: TextStyle(color: Colors.white70),
                ),
              );
            }

            return ListView.builder(
              itemCount: upcoming.length,
              itemBuilder: (context, index) {
                final session = upcoming[index];

                return FutureBuilder<DocumentSnapshot>(
                  future: FirebaseFirestore.instance
                      .collection(colUsers)
                      .doc(session.tutorId)
                      .get(),
                  builder: (context, tutorSnap) {
                    if (!tutorSnap.hasData) return const SizedBox();

                    final tutorData =
                        tutorSnap.data!.data() as Map<String, dynamic>? ?? {};

                    final tutorName = tutorData['displayName'] ?? "Tutor";

                    return Container(
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: Colors.white24),
                        ),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        title: Text(
                          session.subject,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Tutor: $tutorName",
                              style: const TextStyle(color: Colors.white70),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Date: ${session.date}",
                              style: const TextStyle(color: Colors.white70),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Status: ${session.status}",
                              style: const TextStyle(color: Colors.white54),
                            ),
                          ],
                        ),
                        trailing: const Icon(
                          Icons.calendar_month,
                          color: Colors.white70,
                        ),
                        onTap: () {
                          // Navigator.push(context, MaterialPageRoute(builder: (_) => SessionDetailScreen(session: session)));
                        },
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
