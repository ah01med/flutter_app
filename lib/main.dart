// Main entry for BelajarHub (affordability, trust, coordination)

import 'package:belajarhub/screens/admin/admin_home.dart';
import 'package:belajarhub/screens/admin/admin_reports_list.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:belajarhub/utils/constants.dart';
import 'package:belajarhub/services/auth_service.dart';
import 'package:belajarhub/firebase_options.dart';

import 'package:belajarhub/screens/auth/login.dart';
import 'package:belajarhub/screens/auth/register.dart';
import 'package:belajarhub/screens/admin/admin_report_detail.dart';
import 'package:belajarhub/screens/reports/report_form.dart';
import 'package:belajarhub/screens/learner/learner_home.dart';
import 'package:belajarhub/screens/tutor/tutor_dashboard.dart';
import 'package:belajarhub/screens/tutor/tutor_profile_setup.dart';
import 'package:belajarhub/screens/tutor/tutor_availability.dart';
import 'package:belajarhub/screens/tutor/tutor_requests.dart';
import 'package:belajarhub/screens/tutor/tutor_bookings.dart';
import 'package:belajarhub/screens/tutor/chat_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
//import 'package:belajarhub/demo/demo_data.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseAuth.instance.signOut();

  // await RealDemoData.generate(
  //    adminId: "BUFDuhbsLPgrufdtND1nEk5biAs1",
  //    tutorId: "j5ArqiVaaUNsdIt4ELwCNRWDZ6k1",
  //    learnerId: "pd4ht9b4G1T3lVh0bg1Z9FkNj593",
  //  );

  runApp(const BelajarHubApp());
}

class BelajarHubApp extends StatelessWidget {
  const BelajarHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BelajarHub',
      home: const LoginScreen(),
      routes: {
        routeLogin: (context) => const LoginScreen(),
        routeRegister: (context) => const RegisterScreen(),
        routeTutor: (context) => const TutorDashboardScreen(),
        routeTutorProfileSetup: (context) => const TutorProfileSetupScreen(),
        routeTutorAvailability: (context) => const TutorAvailabilityScreen(),
        routeTutorRequests: (context) => const TutorRequestsScreen(),
        routeTutorBookings: (context) => const TutorBookingsScreen(),
        routeLearner: (context) => const LearnerHomeScreen(),
        routeAdmin: (context) => const AdminHomeScreen(),
        routeAdminReports: (context) => AdminReportsListScreen(),
        routeAdminReportDetails: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          String? reportId;
          if (args is String) {
            reportId = args;
          } else if (args is Map) {
            final map =
                args.map((key, value) => MapEntry(key.toString(), value));
            reportId = map['reportId'] as String? ?? map['id'] as String?;
          }

          if (reportId == null) {
            return const Scaffold(
              body: Center(child: Text('Missing report information.')),
            );
          }

          return AdminReportDetailScreen(reportId: reportId);
        },
        routeChatScreen: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          Map<String, dynamic> map = <String, dynamic>{};
          if (args is Map) {
            map = args.map((key, value) => MapEntry(key.toString(), value));
          }
          final bookingId = map['bookingId'] as String?;
          final tutorId = map['tutorId'] as String?;
          final learnerId = map['learnerId'] as String?;
          final otherUserName = map['otherUserName'] as String? ?? 'Chat';
          final currentUserId = FirebaseAuth.instance.currentUser?.uid;

          if (bookingId == null || tutorId == null || learnerId == null) {
            return const Scaffold(
              body: Center(child: Text('Missing chat information.')),
            );
          }
          if (currentUserId == null) {
            return const Scaffold(
              body: Center(child: Text('Please sign in to access chat.')),
            );
          }

          return ChatScreen(
            tutorId: tutorId,
            learnerId: learnerId,
            currentUserId: currentUserId,
            bookingId: bookingId,
            otherUserName: otherUserName,
          );
        },
        routeReportForm: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          Map<String, dynamic> map = <String, dynamic>{};
          if (args is Map) {
            map = args.map((key, value) => MapEntry(key.toString(), value));
          }
          final bookingId = map['bookingId'] as String?;
          final raisedById = map['raisedById'] as String?;
          final againstUserId = map['againstUserId'] as String?;
          final bookingSummary = map['bookingSummary'] as String?;
          final otherUserName = map['otherUserName'] as String?;

          if (bookingId == null ||
              raisedById == null ||
              againstUserId == null) {
            return const Scaffold(
              body: Center(child: Text('Missing report information.')),
            );
          }

          return ReportFormScreen(
            bookingId: bookingId,
            raisedById: raisedById,
            againstUserId: againstUserId,
            bookingSummary: bookingSummary,
            otherUserName: otherUserName,
          );
        },
      },
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: AuthService().authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        if (!snapshot.hasData) {
          return const LoginScreen();
        }
        return FutureBuilder(
          future: AuthService().getCurrentUserProfile(),
          builder: (context, userSnapshot) {
            if (userSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                  body: Center(child: CircularProgressIndicator()));
            }
            final profile = userSnapshot.data;
            if (profile == null) {
              return const LoginScreen();
            }
            switch (profile.role) {
              case UserRole.admin:
                return const AdminHomeScreen();
              case UserRole.tutor:
                return const TutorDashboardScreen();
              case UserRole.learner:
                return const LearnerHomeScreen();
            }
          },
        );
      },
    );
  }
}
