import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:belajarhub/models/booking_model.dart';
import 'package:belajarhub/utils/constants.dart';

class BookingService {
  BookingService._();

  static final BookingService instance = BookingService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _collection => _db.collection(colBookings);

  Stream<List<BookingModel>> getPendingRequests(String tutorId) {
    return _collection
        .where('tutorId', isEqualTo: tutorId)
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) {
      final bookings = snapshot.docs.map(BookingModel.fromFirestore).toList();
      bookings.sort((a, b) => a.date.compareTo(b.date));
      return bookings;
    });
  }

  Future<void> acceptBooking(String bookingId) async {
    try {
      await _collection.doc(bookingId).update({'status': 'accepted'});
    } catch (e) {
      rethrow;
    }
  }

  Future<void> declineBooking(String bookingId) async {
    try {
      await _collection.doc(bookingId).update({'status': 'declined'});
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<BookingModel>> getUpcomingBookings(String tutorId) {
    return _collection
        .where('tutorId', isEqualTo: tutorId)
        .where('status', isEqualTo: 'accepted')
        .snapshots()
        .map((snapshot) {
      final bookings = snapshot.docs.map(BookingModel.fromFirestore).toList();
      bookings.sort((a, b) => a.date.compareTo(b.date));
      return bookings;
    });
  }

  Stream<List<BookingModel>> getPastBookings(String tutorId) {
    return _collection
        .where('tutorId', isEqualTo: tutorId)
        .where('status', isEqualTo: 'completed')
        .snapshots()
        .map((snapshot) {
      final bookings = snapshot.docs.map(BookingModel.fromFirestore).toList();
      bookings.sort((a, b) => b.date.compareTo(a.date));
      return bookings;
    });
  }
}
