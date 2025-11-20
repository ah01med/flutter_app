import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:belajarhub/utils/constants.dart';
import 'package:belajarhub/utils/theme.dart';
import 'package:belajarhub/services/firestore_service.dart';
import 'package:belajarhub/models/booking_model.dart';

class LearnerCoursesScreen extends StatelessWidget {
  const LearnerCoursesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser!;
    final uid = currentUser.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Courses"),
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
          stream:
              FirestoreService().streamUserBookings(uid, ignoreOrdering: true),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                child: Text(
                  "Could not load courses right now. Please try again later.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70),
                ),
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final courses = List<BookingModel>.from(snapshot.data ?? []);
            courses.sort((a, b) => a.date.compareTo(b.date));

            if (courses.isEmpty) {
              return const Center(
                child: Text(
                  "You are not enrolled in any courses yet.",
                  style: TextStyle(color: Colors.white70),
                ),
              );
            }

            return ListView.builder(
              itemCount: courses.length,
              itemBuilder: (context, index) {
                final c = courses[index];

                return FutureBuilder<DocumentSnapshot>(
                  future: FirebaseFirestore.instance
                      .collection(colUsers)
                      .doc(c.tutorId)
                      .get(),
                  builder: (context, userSnap) {
                    if (!userSnap.hasData) {
                      return const SizedBox();
                    }

                    final tutorData =
                        userSnap.data!.data() as Map<String, dynamic>? ?? {};
                    final tutorName =
                        tutorData['displayName'] ?? 'Unknown Tutor';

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
                          c.subject,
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
                              style: const TextStyle(
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Status: ${c.status}",
                              style: const TextStyle(
                                color: Colors.white54,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Date: ${c.date}",
                              style: const TextStyle(
                                color: Colors.white54,
                              ),
                            ),
                          ],
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios,
                            color: Colors.white54, size: 18),
                        onTap: () {
                          // TODO: Navigate to course detail screen
                          // Navigator.push(context, MaterialPageRoute(builder: (_) => CourseDetailScreen(course: c)));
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
