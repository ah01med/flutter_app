import 'package:cloud_firestore/cloud_firestore.dart';

class ReportModel {
  final String id;
  final String bookingId;
  final String raisedById;
  final String againstUserId;
  final String type;
  final String description;
  final String status;
  final String severity;
  final double refundAmount;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ReportModel({
    required this.id,
    required this.bookingId,
    required this.raisedById,
    required this.againstUserId,
    required this.type,
    required this.description,
    required this.status,
    required this.severity,
    required this.refundAmount,
    required this.createdAt,
    required this.updatedAt,
  });

  ReportModel copyWith({
    String? id,
    String? bookingId,
    String? raisedById,
    String? againstUserId,
    String? type,
    String? description,
    String? status,
    String? severity,
    double? refundAmount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ReportModel(
      id: id ?? this.id,
      bookingId: bookingId ?? this.bookingId,
      raisedById: raisedById ?? this.raisedById,
      againstUserId: againstUserId ?? this.againstUserId,
      type: type ?? this.type,
      description: description ?? this.description,
      status: status ?? this.status,
      severity: severity ?? this.severity,
      refundAmount: refundAmount ?? this.refundAmount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bookingId': bookingId,
      'raisedById': raisedById,
      'againstUserId': againstUserId,
      'type': type,
      'description': description,
      'status': status,
      'severity': severity,
      'refundAmount': refundAmount,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory ReportModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return ReportModel(
      id: doc.id,
      bookingId: (data['bookingId'] ?? '') as String,
      raisedById: (data['raisedById'] ?? '') as String,
      againstUserId: (data['againstUserId'] ?? '') as String,
      type: (data['type'] ?? 'other') as String,
      description: (data['description'] ?? '') as String,
      status: (data['status'] ?? 'open') as String,
      severity: (data['severity'] ?? 'low') as String,
      refundAmount: (data['refundAmount'] as num?)?.toDouble() ?? 0,
      createdAt: _parseTimestamp(data['createdAt']),
      updatedAt: _parseTimestamp(data['updatedAt']),
    );
  }

  static DateTime _parseTimestamp(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    if (value is num) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt());
    }
    return DateTime.now();
  }
}
