import 'package:belajarhub/models/report_model.dart';
import 'package:belajarhub/utils/constants.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReportService {
  ReportService._();

  static final ReportService instance = ReportService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _db.collection(colReports);

  Future<String> submitReport({
    required String bookingId,
    required String raisedById,
    required String againstUserId,
    required String type,
    required String description,
    String severity = 'low',
    double refundAmount = 0,
  }) async {
    final now = FieldValue.serverTimestamp();
    final doc = _collection.doc();
    await doc.set({
      'bookingId': bookingId,
      'raisedById': raisedById,
      'againstUserId': againstUserId,
      'type': type,
      'description': description,
      'status': 'open',
      'severity': severity,
      'refundAmount': refundAmount,
      'createdAt': now,
      'updatedAt': now,
    });
    return doc.id;
  }

  Stream<List<ReportModel>> streamReportsRaisedBy(String userId) {
    return _collection
        .where('raisedById', isEqualTo: userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map(ReportModel.fromFirestore).toList());
  }

  Stream<List<ReportModel>> streamReportsAgainst(String userId) {
    return _collection
        .where('againstUserId', isEqualTo: userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map(ReportModel.fromFirestore).toList());
  }

  Stream<List<ReportModel>> streamAllReports() {
    return _collection.orderBy('updatedAt', descending: true).snapshots().map(
        (snapshot) => snapshot.docs.map(ReportModel.fromFirestore).toList());
  }

  Future<void> updateReport(
    String reportId, {
    String? status,
    String? severity,
    double? refundAmount,
    String? description,
  }) async {
    final data = <String, dynamic>{
      if (status != null) 'status': status,
      if (severity != null) 'severity': severity,
      if (refundAmount != null) 'refundAmount': refundAmount,
      if (description != null) 'description': description,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (data.length == 1) return; // only updatedAt
    await _collection.doc(reportId).set(data, SetOptions(merge: true));
  }

  Future<ReportModel?> fetchReportById(String reportId) async {
    final doc = await _collection.doc(reportId).get();
    if (!doc.exists) return null;
    return ReportModel.fromFirestore(doc);
  }

  Stream<ReportModel?> streamReport(String reportId) {
    return _collection.doc(reportId).snapshots().map((snapshot) {
      if (!snapshot.exists) return null;
      return ReportModel.fromFirestore(snapshot);
    });
  }

  Future<void> markReviewed(String reportId) {
    return updateReport(reportId, status: 'reviewing');
  }

  Future<void> closeReport(String reportId) {
    return updateReport(reportId, status: 'closed');
  }

  Future<void> setSeverity(String reportId, String severity) {
    return updateReport(reportId, severity: severity);
  }

  Future<void> applyRefund(
      String reportId, String bookingId, double amount) async {
    await updateReport(reportId, refundAmount: amount);
    await _db.collection(colBookings).doc(bookingId).set(
      {
        'refundAmount': amount,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> suspendUser(String userId, {bool suspended = true}) async {
    await _db.collection(colUsers).doc(userId).set(
      {
        'suspended': suspended,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }
}
