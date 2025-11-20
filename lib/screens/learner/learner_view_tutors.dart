import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:belajarhub/screens/learner/learner_chat_screen.dart';
import 'package:belajarhub/utils/constants.dart';
import 'package:belajarhub/utils/theme.dart';

class LearnerViewTutorsScreen extends StatelessWidget {
  LearnerViewTutorsScreen({Key? key, FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        super(key: key);

  final FirebaseFirestore _firestore;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Available Tutors"),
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
        child: StreamBuilder<QuerySnapshot>(
          stream: _firestore
              .collection(colUsers)
              .where('role', isEqualTo: 'tutor')
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final docs = snapshot.data!.docs;

            if (docs.isEmpty) {
              return const Center(
                child: Text(
                  "No tutors found.",
                  style: TextStyle(color: Colors.white70),
                ),
              );
            }

            return ListView.builder(
              key: const Key('tutorListView'),
              itemCount: docs.length,
              itemBuilder: (context, index) {
                final data = docs[index].data() as Map<String, dynamic>? ?? {};

                final tutorId = docs[index].id;
                final name = data['displayName'] ?? "Unnamed Tutor";
                final subjects =
                    (data['subjects'] as List<dynamic>? ?? []).join(", ");
                final hourlyRate = (data['hourlyRate'] ?? 0).toDouble();
                final avatar = data['profileImageUrl'];
                final isVerified = data['verified'] == true;

                return Container(
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Colors.white24),
                    ),
                  ),
                  child: ListTile(
                    key: Key('tutorCard_$tutorId'),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),

                    /// PROFILE AVATAR (opens popup)
                    leading: GestureDetector(
                      onTap: () =>
                          _showTutorProfilePopup(context, tutorId, data),
                      child: CircleAvatar(
                        radius: 28,
                        backgroundColor: Colors.white24,
                        backgroundImage:
                            (avatar != null && avatar.toString().isNotEmpty)
                                ? NetworkImage(avatar)
                                : null,
                        child: (avatar == null || avatar.toString().isEmpty)
                            ? const Icon(Icons.person, color: Colors.white)
                            : null,
                      ),
                    ),

                    /// NAME + SUBJECTS + BOOK BUTTON
                    title: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            name,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                        if (isVerified) ...[
                          const SizedBox(width: 6),
                          Icon(
                            Icons.verified,
                            key: Key('verifiedBadge_$tutorId'),
                            color: Colors.lightBlueAccent.shade100,
                            size: 20,
                          ),
                        ],
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (subjects.isNotEmpty)
                          Text(subjects,
                              style: const TextStyle(color: Colors.white70)),
                        Text(
                          "RM${hourlyRate.toStringAsFixed(2)}/hour",
                          style: const TextStyle(color: Colors.white70),
                        ),

                        const SizedBox(height: 10),

                        /// BOOK TUTOR BUTTON
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white24,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () => _openBookingDialog(
                            context: context,
                            tutorId: tutorId,
                            subject: subjects,
                            rate: hourlyRate,
                          ),
                          key: Key('bookButton_$tutorId'),
                          child: const Text("Book Tutor"),
                        )
                      ],
                    ),

                    /// MESSAGE BUTTON
                    trailing: IconButton(
                      icon: const Icon(Icons.message,
                          color: Colors.white, size: 26),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LearnerChatScreen(
                              otherUserId: tutorId,
                              otherUserName: name,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // POPUP: Tutor Profile
  // ------------------------------------------------------------
  void _showTutorProfilePopup(
      BuildContext context, String tutorId, Map<String, dynamic> data) async {
    final availabilitySnap =
        await _firestore.collection('tutor_availability').doc(tutorId).get();

    final availability = availabilitySnap.data() ?? {};
    final subjects = (data['subjects'] as List<dynamic>? ?? []).join(", ");
    final languages = (data['languages'] as List<dynamic>? ?? []).join(", ");
    final bio = data['bio'] ?? "No bio provided.";
    final hourlyRate = (data['hourlyRate'] ?? 0).toDouble();
    final name = data['displayName'] ?? "Tutor";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Wrap(
            children: [
              Center(
                child: CircleAvatar(
                  radius: 40,
                  backgroundImage: data['profileImageUrl'] != null &&
                          data['profileImageUrl'].toString().isNotEmpty
                      ? NetworkImage(data['profileImageUrl'])
                      : null,
                  child: (data['profileImageUrl'] == null ||
                          data['profileImageUrl'].toString().isEmpty)
                      ? const Icon(Icons.person, size: 40)
                      : null,
                ),
              ),
              const SizedBox(height: 12),

              /// NAME
              Center(
                child: Text(
                  name,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 6),

              Center(
                child: Text(
                  "RM${hourlyRate.toStringAsFixed(2)}/hour",
                  style: const TextStyle(fontSize: 14, color: Colors.black54),
                ),
              ),
              const Divider(height: 28),

              /// BIO
              _label("Bio"),
              Text(bio, style: const TextStyle(color: Colors.black87)),
              const SizedBox(height: 16),

              /// SUBJECTS
              _label("Subjects"),
              Text(subjects.isEmpty ? "Not provided" : subjects),
              const SizedBox(height: 16),

              /// LANGUAGES
              _label("Languages"),
              Text(languages.isEmpty ? "Not provided" : languages),
              const SizedBox(height: 16),

              /// AVAILABILITY
              _label("Availability"),
              Text(
                availability.isEmpty
                    ? "Tutor has not set availability"
                    : availability.toString(),
              ),

              const SizedBox(height: 25),

              /// BUTTONS
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LearnerChatScreen(
                            otherUserId: tutorId,
                            otherUserName: name,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.message),
                    label: const Text("Message"),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _openBookingDialog(
                        context: context,
                        tutorId: tutorId,
                        subject: subjects,
                        rate: hourlyRate,
                      );
                    },
                    icon: const Icon(Icons.calendar_month),
                    label: const Text("Book"),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  Widget _label(String text) {
    return Text(text,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold));
  }

  // ------------------------------------------------------------
  // BOOKING POPUP
  // ------------------------------------------------------------
  void _openBookingDialog({
    required BuildContext context,
    required String tutorId,
    required String subject,
    required double rate,
  }) async {
    final learnerId = FirebaseAuth.instance.currentUser!.uid;

    DateTime? pickedDate;
    TimeOfDay? pickedTime;

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Book Tutor"),
        content: StatefulBuilder(
          builder: (context, setState) {
            return SizedBox(
              width: 300,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton(
                    onPressed: () async {
                      pickedDate = await showDatePicker(
                        context: context,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 60)),
                        initialDate: DateTime.now(),
                      );
                      setState(() {});
                    },
                    child: Text(
                      pickedDate == null
                          ? "Pick Date"
                          : "${pickedDate!.day}/${pickedDate!.month}/${pickedDate!.year}",
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () async {
                      pickedTime = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.now(),
                      );
                      setState(() {});
                    },
                    child: Text(
                      pickedTime == null
                          ? "Pick Time"
                          : "${pickedTime!.hour}:${pickedTime!.minute.toString().padLeft(2, '0')}",
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              if (pickedDate == null || pickedTime == null) return;

              final finalDate = DateTime(
                pickedDate!.year,
                pickedDate!.month,
                pickedDate!.day,
                pickedTime!.hour,
                pickedTime!.minute,
              );

              final bookingRef =
                  FirebaseFirestore.instance.collection(colBookings).doc();

              await bookingRef.set({
                'id': bookingRef.id,
                'tutorId': tutorId,
                'learnerId': learnerId,
                'subject': subject,
                'date': finalDate.toIso8601String(),
                'status': "pending",
                'price': rate,
              });

              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Booking Requested!")),
              );
            },
            child: const Text("Confirm"),
          ),
        ],
      ),
    );
  }
}
