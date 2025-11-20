import 'package:cloud_firestore/cloud_firestore.dart';

class RealDemoData {
  static Future<void> generate({
    required String adminId,
    required String tutorId,
    required String learnerId,
  }) async {
    final db = FirebaseFirestore.instance;

    // ============================
    // 1) Tutor Availability
    // ============================
    await db
        .collection('tutor_availability')
        .doc(tutorId)
        .collection('slots')
        .add({
      'day': 'Monday',
      'startTime': '14:00',
      'endTime': '16:00',
    });

    await db
        .collection('tutor_availability')
        .doc(tutorId)
        .collection('slots')
        .add({
      'day': 'Wednesday',
      'startTime': '10:00',
      'endTime': '12:00',
    });

    // ============================
    // 2) Bookings (Pending, Accepted, Completed)
    // ============================
    await db.collection('bookings').add({
      'tutorId': tutorId,
      'learnerId': learnerId,
      'subject': 'Math',
      'status': 'pending',
      'price': 45,
      'date': DateTime.now().add(const Duration(days: 1)),
    });

    await db.collection('bookings').add({
      'tutorId': tutorId,
      'learnerId': learnerId,
      'subject': 'Science',
      'status': 'accepted',
      'price': 60,
      'date': DateTime.now().add(const Duration(days: 2)),
    });

    await db.collection('bookings').add({
      'tutorId': tutorId,
      'learnerId': learnerId,
      'subject': 'Programming',
      'status': 'completed',
      'price': 70,
      'date': DateTime.now().subtract(const Duration(days: 4)),
    });

    // ============================
    // 3) Chat Demo
    // ============================
    final chat = await db.collection('chats').add({
      'users': [tutorId, learnerId],
      'createdAt': FieldValue.serverTimestamp(),
    });

    await chat.collection('messages').add({
      'senderId': learnerId,
      'text': 'Hello Tutor, I need help with Math.',
      'timestamp': FieldValue.serverTimestamp(),
    });

    await chat.collection('messages').add({
      'senderId': tutorId,
      'text': 'Sure! I’m ready to help.',
      'timestamp': FieldValue.serverTimestamp(),
    });

    print("REAL DEMO DATA GENERATED SUCCESSFULLY!");
  }
}
