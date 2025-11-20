import 'package:belajarhub/models/booking_model.dart';
import 'package:belajarhub/models/user_model.dart';
import 'package:belajarhub/services/booking_service.dart';
import 'package:belajarhub/services/tutor_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:belajarhub/utils/constants.dart';
import 'package:belajarhub/utils/theme.dart';

class TutorDashboardScreen extends StatefulWidget {
  const TutorDashboardScreen({super.key});

  @override
  State<TutorDashboardScreen> createState() => _TutorDashboardScreenState();
}

class _TutorDashboardScreenState extends State<TutorDashboardScreen> {
  late final FirebaseAuth _auth;
  late final TutorService _tutorService;

  @override
  void initState() {
    super.initState();
    _auth = FirebaseAuth.instance;
    _tutorService = TutorService.instance;
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please sign in to access the dashboard.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorMainSkyBlue,
        title: const Text('Tutor Dashboard'),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [gradientStart, gradientMiddle, gradientEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: FutureBuilder<UserModel?>(
          future: _tutorService.getTutorProfile(user.uid),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                  child: Text('Error loading profile: ${snapshot.error}'));
            }

            final profile = snapshot.data;
            final displayName = profile?.displayName.isNotEmpty == true
                ? profile!.displayName
                : user.displayName ?? 'Tutor';
            final hourlyRate = profile?.hourlyRate ?? 0;

            return RefreshIndicator(
              onRefresh: () async => setState(() {}),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _HeaderCard(
                    name: displayName,
                    hourlyRate: hourlyRate,
                    onEditProfile: () =>
                        Navigator.pushNamed(context, routeTutorProfileSetup),
                  ),
                  const SizedBox(height: 20),
                  _StatsSection(tutorId: user.uid),
                  const SizedBox(height: 28),
                  _ActionsSection(
                    onNavigate: (route) => Navigator.pushNamed(context, route),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({
    required this.name,
    required this.hourlyRate,
    required this.onEditProfile,
  });

  final String name;
  final double hourlyRate;
  final VoidCallback onEditProfile;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: colorMainSkyBlue,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : 'T',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorDarkGray,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  'RM ${hourlyRate.toStringAsFixed(2)} / hour',
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(color: colorLightBlue),
                ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: onEditProfile,
            icon: const Icon(Icons.edit, color: colorMainSkyBlue),
            label: const Text(
              'Edit Profile',
              style: TextStyle(color: colorMainSkyBlue),
            ),
            style: TextButton.styleFrom(
              foregroundColor: colorMainSkyBlue,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsSection extends StatelessWidget {
  const _StatsSection({required this.tutorId});

  final String tutorId;

  @override
  Widget build(BuildContext context) {
    final bookingService = BookingService.instance;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
      child: Row(
        children: [
          Expanded(
            child: _StatCard(
              title: 'Pending Requests',
              stream: bookingService.getPendingRequests(tutorId),
              valueBuilder: (bookings) => bookings.length.toString(),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatCard(
              title: 'Upcoming Sessions',
              stream: bookingService.getUpcomingBookings(tutorId),
              valueBuilder: (bookings) => bookings.length.toString(),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatCard(
              title: 'Total Earnings',
              stream: bookingService.getPastBookings(tutorId),
              valueBuilder: (bookings) {
                final total =
                    bookings.fold<double>(0, (sum, b) => sum + b.price);
                return 'RM ${total.toStringAsFixed(2)}';
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.stream,
    required this.valueBuilder,
  });

  final String title;
  final Stream<List<BookingModel>> stream;
  final String Function(List<BookingModel>) valueBuilder;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: colorLightGray,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: StreamBuilder<List<BookingModel>>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _StatContent(title: title, value: '...');
          }
          if (snapshot.hasError) {
            return _StatContent(title: title, value: 'Error');
          }
          final bookings = snapshot.data ?? [];
          final value = valueBuilder(bookings);
          return _StatContent(title: title, value: value);
        },
      ),
    );
  }
}

class _StatContent extends StatelessWidget {
  const _StatContent({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: colorLightBlue,
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700, color: colorDarkGray),
        ),
      ],
    );
  }
}

class _ActionsSection extends StatelessWidget {
  const _ActionsSection({required this.onNavigate});

  final void Function(String route) onNavigate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RoundedActionButton(
          label: 'Manage Availability',
          icon: Icons.schedule,
          onPressed: () => onNavigate(routeTutorAvailability),
        ),
        const SizedBox(height: 14),
        _RoundedActionButton(
          label: 'View Requests',
          icon: Icons.inbox_outlined,
          onPressed: () => onNavigate(routeTutorRequests),
          outlined: true,
        ),
        const SizedBox(height: 14),
        _RoundedActionButton(
          label: 'My Bookings',
          icon: Icons.calendar_today_outlined,
          onPressed: () => onNavigate(routeTutorBookings),
        ),
      ],
    );
  }
}

class _RoundedActionButton extends StatelessWidget {
  const _RoundedActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.outlined = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final baseStyle = ElevatedButton.styleFrom(
      backgroundColor: outlined ? Colors.transparent : colorMainSkyBlue,
      foregroundColor: Colors.black,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: outlined
            ? const BorderSide(color: Colors.white, width: 1.5)
            : BorderSide.none,
      ),
      padding: const EdgeInsets.symmetric(vertical: 16),
      elevation: outlined ? 0 : 4,
    );

    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, color: Colors.black),
      label: Text(
        label,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
          color: Colors.black,
        ),
      ),
      style: baseStyle,
    );
  }
}
