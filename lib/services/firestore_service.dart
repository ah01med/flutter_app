// Firestore access for BelajarHub (affordability, trust, coordination)

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:belajarhub/models/user_model.dart';
import 'package:belajarhub/models/booking_model.dart';
import 'package:belajarhub/models/message_model.dart';
import 'package:belajarhub/utils/constants.dart';

// Index suggestions:
// 1) bookings: composite index on tutorId+createdAt, learnerId+createdAt
// 2) messages: index on bookingId+sentAt

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> upsertUser(UserModel user) async {
    await _db
        .collection(colUsers)
        .doc(user.uid)
        .set(user.toJson(), SetOptions(merge: true));
  }

  Future<UserModel?> fetchUserById(String uid) async {
    final snap = await _db.collection(colUsers).doc(uid).get();
    if (!snap.exists || snap.data() == null) return null;
    return UserModel.fromJson(_withIsoDates(snap.data()!));
  }

  Future<String> createBooking(BookingModel booking) async {
    final ref = _db.collection(colBookings).doc(booking.id);
    await ref.set(booking.toJson());
    return ref.id;
  }

  Future<void> updateBookingStatus(String bookingId, String status) async {
    await _db.collection(colBookings).doc(bookingId).update({'status': status});
  }

  Stream<List<BookingModel>> streamUserBookings(String uid,
      {bool asTutor = false, bool ignoreOrdering = false}) {
    Query<Map<String, dynamic>> query = _db
        .collection(colBookings)
        .where(asTutor ? 'tutorId' : 'learnerId', isEqualTo: uid);

    if (!ignoreOrdering) {
      query = query.orderBy('createdAt', descending: true);
    }

    return query.snapshots().map((snapshot) {
      final bookings = <BookingModel>[];

      for (final doc in snapshot.docs) {
        final raw = doc.data();
        if (raw.isEmpty) continue;

        final Map<String, dynamic> merged = {
          'id': doc.id,
          ...raw,
        };
        final data = _withIsoDates(merged);

        try {
          bookings.add(BookingModel.fromJson(data));
        } catch (_) {
          // Skip documents that cannot be parsed into BookingModel
        }
      }

      return bookings;
    });
  }

  Future<String> sendMessage(MessageModel msg) async {
    final ref = _db.collection(colMessages).doc(msg.id);
    await ref.set(msg.toJson());
    return ref.id;
  }

  Stream<List<MessageModel>> streamBookingMessages(String bookingId) {
    return _db
        .collection(colMessages)
        .where('bookingId', isEqualTo: bookingId)
        .orderBy('sentAt')
        .snapshots()
        .map((s) => s.docs
            .map((d) => MessageModel.fromJson(_withIsoDates(d.data())))
            .toList());
  }

  Future<void> markMessagesSeen(String bookingId, String userId) async {
    final batch = _db.batch();
    final q = await _db
        .collection(colMessages)
        .where('bookingId', isEqualTo: bookingId)
        .where('toUserId', isEqualTo: userId)
        .where('seen', isEqualTo: false)
        .get();
    for (final doc in q.docs) {
      batch.update(doc.reference, {'seen': true});
    }
    await batch.commit();
  }

  // Converts Firestore Timestamp -> ISO strings expected by models
  Map<String, dynamic> _withIsoDates(Map<String, dynamic> map) {
    final out = <String, dynamic>{};
    map.forEach((key, value) {
      if (value is Timestamp) {
        out[key] = value.toDate().toIso8601String();
      } else {
        out[key] = value;
      }
    });
    return out;
  }
}
