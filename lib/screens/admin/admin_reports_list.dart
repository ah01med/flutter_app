// lib/screens/admin/admin_reports_list.dart

import 'package:flutter/material.dart';

import 'package:belajarhub/utils/theme.dart';

import '../../models/report_model.dart';
import '../../services/admin_service.dart';
import '../../utils/constants.dart';
import 'admin_report_detail.dart';

class AdminReportsListScreen extends StatefulWidget {
  final bool embedded;

  const AdminReportsListScreen({super.key, this.embedded = false});

  @override
  State<AdminReportsListScreen> createState() => _AdminReportsListScreenState();
}

class _AdminReportsListScreenState extends State<AdminReportsListScreen> {
  String _statusFilter = 'open'; // all | open | in_review | resolved

  @override
  Widget build(BuildContext context) {
    final content = _buildContent(context);

    if (widget.embedded) {
      return content;
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorMainSkyBlue,
        foregroundColor: Colors.white,
        title: const Text('Reports workspace'),
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [gradientStart, gradientMiddle, gradientEnd],
          ),
        ),
        child: SafeArea(child: content),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final theme = Theme.of(context);
    final headerStyle = theme.textTheme.headlineSmall?.copyWith(
      color: Colors.white,
      fontWeight: FontWeight.w700,
    );

    final descriptionStyle = theme.textTheme.bodyMedium?.copyWith(
      color: Colors.white.withOpacity(0.85),
    );

    return ListView(
      padding: widget.embedded
          ? const EdgeInsets.only(bottom: 32)
          : const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        Text('Reports workspace', style: headerStyle),
        const SizedBox(height: 6),
        Text(
          'Filter, triage, and resolve community reports quickly.',
          style: descriptionStyle,
        ),
        const SizedBox(height: 20),
        _buildFilters(),
        const SizedBox(height: 18),
        _buildReportsStream(context),
      ],
    );
  }

  Widget _buildFilters() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildFilterChip('All', 'all'),
        _buildFilterChip('Open', 'open'),
        _buildFilterChip('In review', 'in_review'),
        _buildFilterChip('Resolved', 'resolved'),
      ],
    );
  }

  Widget _buildReportsStream(BuildContext context) {
    return StreamBuilder<List<ReportModel>>(
      stream: AdminService.instance.streamReports(statusFilter: _statusFilter),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 140,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return const _EmptyState(message: 'Failed to load reports.');
        }

        final reports = snapshot.data!;
        if (reports.isEmpty) {
          return const _EmptyState(message: 'No reports found.');
        }

        return Column(
          children: reports
              .map(
                (report) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _ReportCard(
                    report: report,
                    statusColor: _statusColor(report.status),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              AdminReportDetailScreen(reportId: report.id),
                        ),
                      );
                    },
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final bool isSelected = _statusFilter == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      backgroundColor: Colors.white,
      selectedColor: colorMainSkyBlue.withOpacity(0.18),
      labelStyle: TextStyle(
        color: isSelected ? colorMainSkyBlue : colorDarkGray,
        fontWeight: FontWeight.w600,
      ),
      onSelected: (_) {
        setState(() => _statusFilter = value);
      },
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'open':
        return colorLightRed;
      case 'in_review':
        return colorLightBlue;
      case 'resolved':
        return colorLightGreen;
      default:
        return Colors.grey;
    }
  }
}

class _ReportCard extends StatelessWidget {
  final ReportModel report;
  final Color statusColor;
  final VoidCallback onTap;

  const _ReportCard({
    required this.report,
    required this.statusColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Ink(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 22,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 10,
              height: 48,
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.85),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    report.type,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorDarkGray,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    report.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${report.status} • ${_formatTimestamp(report.createdAt)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.black45,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Icon(Icons.chevron_right, color: Colors.black.withOpacity(0.4)),
          ],
        ),
      ),
    );
  }

  static String _formatTimestamp(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _EmptyState extends StatelessWidget {
  final String message;

  const _EmptyState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(
        child: Text(
          message,
          style: const TextStyle(color: colorDarkGray),
        ),
      ),
    );
  }
}
