import 'package:flutter/material.dart';

import 'package:belajarhub/services/admin_service.dart';
import 'package:belajarhub/models/report_model.dart';
import 'package:belajarhub/utils/constants.dart';

import 'admin_report_detail.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _adminService = AdminService.instance;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final headlineStyle = theme.textTheme.headlineSmall?.copyWith(
      color: Colors.white,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.2,
    );
    final subtitleStyle = theme.textTheme.bodyMedium?.copyWith(
      color: Colors.white.withOpacity(0.85),
    );

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        Text('BelajarHub admin', style: headlineStyle),
        const SizedBox(height: 4),
        Text(
          'Monitor performance, review reports, and keep the community safe.',
          style: subtitleStyle,
        ),
        const SizedBox(height: 20),
        _buildOverviewSection(),
        const SizedBox(height: 20),
        _buildRecentReportsSection(),
        const SizedBox(height: 20),
        _buildTopTutorsSection(),
      ],
    );
  }

  Widget _buildOverviewSection() {
    return _SectionCard(
      title: 'Platform overview',
      subtitle: 'Live snapshot across learners, tutors, and sessions.',
      child: FutureBuilder<DashboardCounts>(
        future: _adminService.fetchDashboardCounts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SizedBox(
              height: 140,
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (!snapshot.hasData) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('Could not load overview data.'),
            );
          }

          final counts = snapshot.data!;

          return LayoutBuilder(
            builder: (context, constraints) {
              final double spacing = 14;
              final double itemWidth =
                  (constraints.maxWidth - spacing) / 2; // two per row

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  SizedBox(
                    width: itemWidth,
                    child: _StatCard(
                      label: 'Learners',
                      value: counts.learners.toString(),
                      icon: Icons.school_outlined,
                      color: colorMainSkyBlue,
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _StatCard(
                      label: 'Tutors',
                      value: counts.tutors.toString(),
                      icon: Icons.menu_book_outlined,
                      color: colorLightGreen,
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _StatCard(
                      label: 'Active bookings',
                      value: counts.activeBookings.toString(),
                      icon: Icons.event_available_outlined,
                      color: colorGold,
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _StatCard(
                      label: 'Open reports',
                      value: counts.openReports.toString(),
                      icon: Icons.warning_amber_outlined,
                      color: colorLightRed,
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildRecentReportsSection() {
    return _SectionCard(
      title: 'Recent reports',
      subtitle: 'Latest incidents awaiting triage.',
      child: _buildRecentReportsList(),
    );
  }

  Widget _buildRecentReportsList() {
    return StreamBuilder<List<ReportModel>>(
      stream: _adminService.streamRecentReports(limit: 5),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 130,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('Failed to load reports.'),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'No reports have been filed.',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
          );
        }

        final reports = snapshot.data!;

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: reports.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final r = reports[index];

            return _SurfaceTile(
              leading: CircleAvatar(
                radius: 20,
                backgroundColor: colorLightRed.withOpacity(0.12),
                child: const Icon(Icons.report_gmailerrorred,
                    color: colorLightRed),
              ),
              title: r.type,
              subtitle: r.status,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AdminReportDetailScreen(reportId: r.id),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildTopTutorsSection() {
    return _SectionCard(
      title: 'Top tutors by sessions',
      subtitle: 'Recognise tutors running the most sessions this week.',
      child: _buildTopTutorsList(),
    );
  }

  Widget _buildTopTutorsList() {
    return StreamBuilder<List<TutorStat>>(
      stream: _adminService.streamTutorStats(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 130,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('Failed to load tutor stats.'),
          );
        }

        final stats = snapshot.data ?? [];

        if (stats.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'No sessions have been conducted yet.',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
          );
        }

        return Column(
          children: stats.take(5).map((s) {
            return _SurfaceTile(
              leading: CircleAvatar(
                backgroundColor: colorMainSkyBlue.withOpacity(0.12),
                child: const Icon(Icons.person, color: colorMainSkyBlue),
              ),
              title: 'Tutor ${s.tutorId.substring(0, 6)}…',
              subtitle:
                  '${s.sessions} sessions • ${s.revenue.toStringAsFixed(2)} credits',
            );
          }).toList(),
        );
      },
    );
  }
}

// -----------------------------------------------------------------------------
// Small reusable stat card widget
// -----------------------------------------------------------------------------
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    Key? key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, size: 24, color: color),
          const SizedBox(height: 18),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.black.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;

  const _SectionCard({
    required this.title,
    this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 30,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(
              subtitle!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.black54,
              ),
            ),
          ],
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _SurfaceTile extends StatelessWidget {
  final Widget leading;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _SurfaceTile({
    required this.leading,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            leading,
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 10),
              Icon(Icons.chevron_right, color: Colors.black.withOpacity(0.4)),
            ],
          ],
        ),
      ),
    );
  }
}
