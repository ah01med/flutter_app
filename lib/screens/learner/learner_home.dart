// Learner dashboard for BelajarHub (affordability, trust, coordination)

import 'package:flutter/material.dart';

import 'package:belajarhub/screens/learner/learner_chat_list.dart';
import 'package:belajarhub/screens/learner/learner_courses.dart';
import 'package:belajarhub/screens/learner/learner_update_profile.dart';
import 'package:belajarhub/screens/learner/learner_upcoming_sessions.dart';
import 'package:belajarhub/screens/learner/learner_view_tutors.dart';
import 'package:belajarhub/utils/constants.dart';
import 'package:belajarhub/utils/theme.dart';

class LearnerHomeScreen extends StatelessWidget {
  const LearnerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [gradientStart, gradientMiddle, gradientEnd],
          ),
        ),
        padding: kScreenPadding,
        child: Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _LearnerHeader(),
                  const SizedBox(height: 24),
                  _WelcomeCard(),
                  const SizedBox(height: 16),
                  _QuickActionsGrid(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LearnerHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Image.asset('Image/ICON.png', height: 120),
        const SizedBox(height: 12),
        RichText(
          textAlign: TextAlign.center,
          text: const TextSpan(
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              fontFamily: 'Poppins',
              letterSpacing: 1.1,
            ),
            children: [
              TextSpan(
                text: 'WELCOME TO\n',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              TextSpan(
                text: 'BELAJAR',
                style: TextStyle(color: Colors.white),
              ),
              TextSpan(
                text: 'HUB',
                style: TextStyle(color: Color(0xFFF6C343)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white24),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hey, Learner 👋',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Track your sessions, stay consistent with your goals, and connect with trusted tutors — all in one place.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionsGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      runAlignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _ActionCard(
          icon: Icons.school_outlined,
          title: 'My Courses',
          subtitle: 'View enrolled subjects\nand progress',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const LearnerCoursesScreen(),
              ),
            );
          },
        ),
        _ActionCard(
          icon: Icons.schedule_outlined,
          title: 'Upcoming Sessions',
          subtitle: 'Check your next booked\nclasses',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const LearnerUpcomingSessionsScreen()),
            );
          },
        ),
        _ActionCard(
          icon: Icons.forum_outlined,
          title: 'Messages',
          subtitle: 'Stay in touch with your\ntutors',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const LearnerChatListScreen(),
              ),
            );
          },
        ),
        _ActionCard(
          icon: Icons.people_alt_outlined,
          title: 'View Tutors',
          subtitle: 'Browse available tutors\nand profiles',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => LearnerViewTutorsScreen(),
              ),
            );
          },
        ),
        _ActionCard(
          icon: Icons.person_outline,
          title: 'Update Profile',
          subtitle: 'Edit your info and\nlearning preferences',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const LearnerUpdateProfileScreen()),
            );
          },
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cardWidth = MediaQuery.of(context).size.width * 0.40;

    return Material(
      color: Colors.transparent, // important
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Container(
          width: cardWidth,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.16),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white24),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: Colors.white, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
