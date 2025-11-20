// lib/services/admin_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/constants.dart';
import '../models/report_model.dart';

/// Simple value object for dashboard counters.
class DashboardCounts {
  final int learners;
  final int tutors;
  final int activeBookings;
  final int openReports;
  final int totalBookings;

  DashboardCounts({
    required this.learners,
    required this.tutors,
    required this.activeBookings,
    required this.openReports,
    required this.totalBookings,
  });
}

/// Value object for dashboard revenue summary.
class RevenueSummary {
  final double totalRevenue;
  final double pendingPayments;

  // So existing UI that uses `rev.pendingAmount` still works.
  double get pendingAmount => pendingPayments;

  RevenueSummary({
    required this.totalRevenue,
    required this.pendingPayments,
  });
}

/// Value object for "Top tutors by sessions".
class TutorStat {
  final String tutorId;
  final int sessions;
  final double revenue;

  TutorStat({
    required this.tutorId,
    required this.sessions,
    required this.revenue,
  });
}

/// Internal mutable helper for building [TutorStat] aggregates.
class _MutableTutorStat {
  int sessions;
  double revenue;

  _MutableTutorStat()
      : sessions = 0,
        revenue = 0;
}

class AdminService {
  AdminService._();
  static final AdminService instance = AdminService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ---------------------------------------------------------------------------
  // DASHBOARD – COUNTS (learners, tutors, bookings, reports)
  // ---------------------------------------------------------------------------

  Future<DashboardCounts> fetchDashboardCounts() async {
    // Fetch all learners & tutors normally
    final learnersFuture = _db
        .collection(colUsers)
        .where('role', isEqualTo: 'learner')
        .count()
        .get();

    final tutorsFuture = _db
        .collection(colUsers)
        .where('role', isEqualTo: 'tutor')
        .count()
        .get();

    // Fetch ALL bookings instead of filtering (to avoid index issues)
    final allBookingsSnap = await _db.collection(colBookings).get();
    final totalBookings = allBookingsSnap.docs.length;

    // Count active sessions manually
    final activeStatuses = ['accepted', 'confirmed', 'ongoing'];

    final activeBookings = allBookingsSnap.docs.where((doc) {
      final s = doc['status']?.toString().toLowerCase() ?? '';
      return activeStatuses.contains(s);
    }).length;

    // Count open reports
    final openReportsSnap = await _db
        .collection(colReports)
        .where('status', isEqualTo: 'open')
        .get();

    return DashboardCounts(
      learners: (await learnersFuture).count ?? 0,
      tutors: (await tutorsFuture).count ?? 0,
      activeBookings: activeBookings,
      openReports: openReportsSnap.docs.length,
      totalBookings: totalBookings,
    );
  }

  // ---------------------------------------------------------------------------
  // DASHBOARD – REVENUE SUMMARY
  // ---------------------------------------------------------------------------

  /// Computes total revenue & pending amount from `bookings` collection.
  ///
  /// Expects each booking document to have:
  ///  - `amount`  (number)
  ///  - `status`  (e.g. 'completed', 'pendingPayment')
  Future<RevenueSummary> fetchRevenueSummary() async {
    final snap = await _db.collection(colBookings).get();

    double totalRevenue = 0.0;
    double pendingPayments = 0.0;

    for (final doc in snap.docs) {
      final data = doc.data();

      final numAmount = data['amount'];
      final double amount = (numAmount is num) ? numAmount.toDouble() : 0.0;

      final String status = (data['status'] ?? '').toString();

      if (status == 'completed') {
        totalRevenue += amount;
      } else if (status == 'pendingPayment' || status == 'pending') {
        pendingPayments += amount;
      }
    }

    return RevenueSummary(
      totalRevenue: totalRevenue,
      pendingPayments: pendingPayments,
    );
  }

  // ---------------------------------------------------------------------------
  // REPORTS STREAMS
  // ---------------------------------------------------------------------------

  /// Streams reports for the reports tab with optional status filter.
  ///
  /// `statusFilter` should be 'all', 'open', 'in_review', 'resolved' etc.
  /// Returns `List<ReportModel>` so it matches your existing screens.
  Stream<List<ReportModel>> streamReports({
    String statusFilter = 'all',
  }) {
    Query<Map<String, dynamic>> q = _db.collection(colReports);

    if (statusFilter != 'all') {
      q = q.where('status', isEqualTo: statusFilter);
    }

    return q.snapshots().map((snap) {
      return snap.docs.map(ReportModel.fromFirestore).toList();
    });
  }

  /// Used by Dashboard → "Recent reports" section.
  Stream<List<ReportModel>> streamRecentReports({
    int limit = 5,
  }) {
    return _db
        .collection(colReports)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(ReportModel.fromFirestore).toList());
  }

  // ---------------------------------------------------------------------------
  // USERS STREAMS (learners / tutors / admins)
  // ---------------------------------------------------------------------------

  /// Streams all users by role (learner / tutor / admin).
  Stream<QuerySnapshot<Map<String, dynamic>>> streamUsers({
    required String role,
  }) {
    return _db.collection(colUsers).where('role', isEqualTo: role).snapshots();
  }

  /// Streams a single user document by id (used in user detail screen).
  Stream<DocumentSnapshot<Map<String, dynamic>>> streamUserById(String userId) {
    return _db.collection(colUsers).doc(userId).snapshots();
  }

  /// Updates user status (e.g. 'active', 'blocked').
  Future<void> updateUserStatus({
    required String userId,
    required String status,
  }) async {
    await _db.collection(colUsers).doc(userId).update({
      'status': status,
    });
  }

  // ---------------------------------------------------------------------------
  // USER HISTORY – bookings & reports counts for one user
  // ---------------------------------------------------------------------------

  /// Returns 4 counters for a given user:
  ///  - learnerBookings  (as learner)
  ///  - tutorBookings    (as tutor)
  ///  - filedReports     (reports they filed)
  ///  - receivedReports  (reports against them)
  Future<Map<String, int>> fetchUserHistory(String userId) async {
    final asLearnerFuture = _db
        .collection(colBookings)
        .where('learnerId', isEqualTo: userId)
        .count()
        .get();

    final asTutorFuture = _db
        .collection(colBookings)
        .where('tutorId', isEqualTo: userId)
        .count()
        .get();

    final filedReportsFuture = _db
        .collection(colReports)
        .where('filedByUserId', isEqualTo: userId)
        .count()
        .get();

    final receivedReportsFuture = _db
        .collection(colReports)
        .where('againstUserId', isEqualTo: userId)
        .count()
        .get();

    final List<AggregateQuerySnapshot> results =
        await Future.wait<AggregateQuerySnapshot>([
      asLearnerFuture,
      asTutorFuture,
      filedReportsFuture,
      receivedReportsFuture,
    ]);

    return {
      'learnerBookings': results[0].count ?? 0,
      'tutorBookings': results[1].count ?? 0,
      'filedReports': results[2].count ?? 0,
      'receivedReports': results[3].count ?? 0,
    };
  }

  // ---------------------------------------------------------------------------
  // TUTOR STATS – "Top tutors by sessions" section
  // ---------------------------------------------------------------------------

  /// Builds aggregated stats per tutor based on **completed** bookings.
  ///
  /// Expects fields in `bookings` documents:
  ///  - `tutorId` (String)
  ///  - `status`  (e.g. 'completed')
  ///  - `amount`  (number)
  Stream<List<TutorStat>> streamTutorStats() {
    return _db.collection(colBookings).snapshots().map((snap) {
      final Map<String, _MutableTutorStat> buffer = {};

      for (final doc in snap.docs) {
        final data = doc.data();

        final String tutorId = (data['tutorId'] ?? '').toString();
        if (tutorId.isEmpty) continue;

        final String status = (data['status'] ?? '').toString();
        if (status != 'completed') continue;

        final numAmount = data['amount'];
        final double amount = (numAmount is num) ? numAmount.toDouble() : 0.0;

        final stat = buffer.putIfAbsent(tutorId, () => _MutableTutorStat());
        stat.sessions += 1;
        stat.revenue += amount;
      }

      final List<TutorStat> list = buffer.entries
          .map(
            (e) => TutorStat(
              tutorId: e.key,
              sessions: e.value.sessions,
              revenue: e.value.revenue,
            ),
          )
          .toList();

      // Sort descending by sessions.
      list.sort((a, b) => b.sessions.compareTo(a.sessions));

      return list;
    });
  }

  // ---------------------------------------------------------------------------
  // ADMIN STAFF CREATION
  // ---------------------------------------------------------------------------

  /// Creates a **new admin staff** user document.
  ///
  /// NOTE: In a real app, password hashing & Firebase Auth user creation
  /// should be handled in a secure backend / Cloud Function.
  Future<void> createAdminStaff({
    required String name,
    required String email,
    required String password,
  }) async {
    final doc = _db.collection(colUsers).doc();

    await doc.set({
      'uid': doc.id,
      'role': 'admin',
      'displayName': name,
      'email': email,
      'password': password, // TODO: hash in real app
      'createdAt': FieldValue.serverTimestamp(),
      'status': 'active',
    });
  }
}
