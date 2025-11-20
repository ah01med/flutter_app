// Shared constants for BelajarHub (affordability, trust, coordination)

import 'package:flutter/material.dart';

// Brand palette
const Color colorMainSkyBlue = Color(0xFF537F9C);
const Color colorLightBlue = Color(0xFF6E96AD);
const Color colorLightGray = Color(0xFFF2F2F7);
const Color colorDarkGray = Color(0xFF020202);
const Color colorGold = Color(0xFFFFD60A);
const Color colorLightGreen = Color(0xFF72A487);
const Color colorLightRed = Color(0xFFD74653);

enum UserRole { learner, tutor, admin }

// Routes
const String routeLogin = '/login';
const String routeRegister = '/register';
const String routeAdmin = '/admin';
const String routeLearner = '/learner';
const String routeTutor = '/tutor';
const String routeTutorProfileSetup = '/tutor_profile_setup';
const String routeTutorAvailability = '/tutor_availability';
const String routeTutorRequests = '/tutor_requests';
const String routeTutorBookings = '/tutor_bookings';
const String routeReportForm = '/report_form';
const String routeChatScreen = '/chat';
const String routeAdminReports = '/admin/reports';
const String routeAdminReportDetails = '/admin/report_details';

// Firestore collection names
const String colUsers = 'users';
const String colBookings = 'bookings';
const String colMessages = 'messages';
const String colTutors = 'tutors';
const String colTutorAvailability = 'tutor_availability';
const String colChats = 'chats';
const String colReports = 'reports';

// Common auth error messages and strings
class AppStrings {
  AppStrings._();

  // Human friendly messages
  static const String errInvalidEmail = 'Invalid email address';
  static const String errUserDisabled = 'This account has been disabled';
  static const String errUserNotFound = 'No user found with this email';
  static const String errWrongPassword = 'Incorrect password';
  static const String errEmailInUse = 'Email already in use';
  static const String errWeakPassword = 'Weak password';
  static const String errNetwork = 'Network connection issue';
  static const String errUnknown = 'An unexpected error occurred';

  static const String ok = 'OK';
  static const String cancel = 'Cancel';
}

// Reusable paddings, radii
const EdgeInsets kScreenPadding = EdgeInsets.all(16);
const BorderRadius kRadius = BorderRadius.all(Radius.circular(12));
