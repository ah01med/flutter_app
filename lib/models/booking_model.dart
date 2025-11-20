import 'package:cloud_firestore/cloud_firestore.dart';

// Booking model for BelajarHub (affordability, trust, coordination)

class BookingModel {
  final String id;
  final String tutorId;
  final String learnerId;
  final String subject;
  final DateTime date;
  final String status;
  final double price;

  const BookingModel({
    required this.id,
    required this.tutorId,
    required this.learnerId,
    required this.subject,
    required this.date,
    required this.status,
    required this.price,
  });

  BookingModel copyWith({
    String? id,
    String? tutorId,
    String? learnerId,
    String? subject,
    DateTime? date,
    String? status,
    double? price,
  }) {
    return BookingModel(
      id: id ?? this.id,
      tutorId: tutorId ?? this.tutorId,
      learnerId: learnerId ?? this.learnerId,
      subject: subject ?? this.subject,
      date: date ?? this.date,
      status: status ?? this.status,
      price: price ?? this.price,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tutorId': tutorId,
      'learnerId': learnerId,
      'subject': subject,
      'date': date.toIso8601String(),
      'status': status,
      'price': price,
    };
  }

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'] as String,
      tutorId: json['tutorId'] as String,
      learnerId: json['learnerId'] as String,
      subject: (json['subject'] ?? '') as String,
      date: _parseDate(json['date']),
      status: (json['status'] ?? 'pending') as String,
      price: (json['price'] as num?)?.toDouble() ?? 0,
    );
  }

  factory BookingModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return BookingModel.fromJson({
      'id': doc.id,
      ...data,
    });
  }

  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.parse(value);
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    return DateTime.now();
  }
}
