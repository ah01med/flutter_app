import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:belajarhub/models/user_model.dart';
import 'package:belajarhub/utils/constants.dart';

class AvailabilitySlot {
  final String id;
  final String day;
  final String startTime;
  final String endTime;

  const AvailabilitySlot({
    required this.id,
    required this.day,
    required this.startTime,
    required this.endTime,
  });

  AvailabilitySlot copyWith({
    String? id,
    String? day,
    String? startTime,
    String? endTime,
  }) {
    return AvailabilitySlot(
      id: id ?? this.id,
      day: day ?? this.day,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'day': day,
      'startTime': startTime,
      'endTime': endTime,
    };
  }

  factory AvailabilitySlot.fromMap(Map<String, dynamic> map) {
    return AvailabilitySlot(
      id: (map['id'] ?? '') as String,
      day: (map['day'] ?? '') as String,
      startTime: (map['startTime'] ?? '') as String,
      endTime: (map['endTime'] ?? '') as String,
    );
  }

  factory AvailabilitySlot.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return AvailabilitySlot.fromMap({
      'id': doc.id,
      ...data,
    });
  }
}

class TutorService {
  TutorService._();

  static final TutorService instance = TutorService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static const String _slotsCollection = 'slots';

  Future<void> saveTutorProfile(UserModel tutor) async {
    try {
      await _db.collection(colTutors).doc(tutor.uid).set(
            {
              ...tutor.toJson(),
              'isTutor': true,
            },
            SetOptions(merge: true),
          );
    } catch (e) {
      rethrow;
    }
  }

  Future<UserModel?> getTutorProfile(String tutorId) async {
    try {
      final snapshot = await _db.collection(colTutors).doc(tutorId).get();
      if (!snapshot.exists || snapshot.data() == null) {
        return null;
      }
      return UserModel.fromJson(snapshot.data()!);
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<AvailabilitySlot>> getAvailability(String tutorId) {
    return _db
        .collection(colTutorAvailability)
        .doc(tutorId)
        .collection(_slotsCollection)
        .snapshots()
        .map((snapshot) {
      final slots = snapshot.docs.map(AvailabilitySlot.fromFirestore).toList();
      slots.sort((a, b) {
        final dayCompare = a.day.compareTo(b.day);
        if (dayCompare != 0) return dayCompare;
        return a.startTime.compareTo(b.startTime);
      });
      return slots;
    });
  }

  Future<void> addAvailabilitySlot(String tutorId, AvailabilitySlot slot) async {
    try {
      final collection = _db.collection(colTutorAvailability).doc(tutorId).collection(_slotsCollection);
      final docRef = slot.id.isNotEmpty ? collection.doc(slot.id) : collection.doc();
      final payload = slot.copyWith(id: docRef.id).toMap();
      await docRef.set(payload);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteAvailabilitySlot(String tutorId, String slotId) async {
    try {
      await _db.collection(colTutorAvailability).doc(tutorId).collection(_slotsCollection).doc(slotId).delete();
    } catch (e) {
      rethrow;
    }
  }
}
