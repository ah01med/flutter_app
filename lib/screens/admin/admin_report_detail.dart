import 'package:flutter/material.dart';

import 'package:belajarhub/services/report_service.dart';
import 'package:belajarhub/utils/constants.dart';
import 'package:belajarhub/utils/theme.dart';

import '../../models/report_model.dart';

class AdminReportDetailScreen extends StatefulWidget {
  final String reportId;

  const AdminReportDetailScreen({
    Key? key,
    required this.reportId,
  }) : super(key: key);

  @override
  State<AdminReportDetailScreen> createState() =>
      _AdminReportDetailScreenState();
}

class _AdminReportDetailScreenState extends State<AdminReportDetailScreen> {
  final ReportService _reportService = ReportService.instance;
  final TextEditingController _refundController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _refundController.dispose();
    super.dispose();
  }

  Future<void> _updateStatus(String status) async {
    await _performAction(
        () => _reportService.updateReport(widget.reportId, status: status));
  }

  Future<void> _updateSeverity(String severity) async {
    await _performAction(
        () => _reportService.setSeverity(widget.reportId, severity));
  }

  Future<void> _applyRefund(String bookingId, double amount) async {
    await _performAction(
        () => _reportService.applyRefund(widget.reportId, bookingId, amount));
  }

  Future<void> _performAction(Future<void> Function() action) async {
    setState(() => _loading = true);
    try {
      await action();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Action completed successfully.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Action failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report details'),
        backgroundColor: colorMainSkyBlue,
        foregroundColor: Colors.white,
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
        child: SafeArea(
          child: StreamBuilder<ReportModel?>(
            stream: _reportService.streamReport(widget.reportId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final report = snapshot.data;
              if (report == null) {
                return const Center(
                  child: Text(
                    'Report not found.',
                    style: TextStyle(color: Colors.white),
                  ),
                );
              }

              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: _ReportDetailBody(
                  key: ValueKey(report.id),
                  report: report,
                  refundController: _refundController,
                  loading: _loading,
                  onUpdateStatus: _updateStatus,
                  onUpdateSeverity: _updateSeverity,
                  onApplyRefund: _applyRefund,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ReportDetailBody extends StatelessWidget {
  final ReportModel report;
  final TextEditingController refundController;
  final bool loading;
  final ValueChanged<String> onUpdateStatus;
  final ValueChanged<String> onUpdateSeverity;
  final Future<void> Function(String bookingId, double amount) onApplyRefund;

  const _ReportDetailBody({
    super.key,
    required this.report,
    required this.refundController,
    required this.loading,
    required this.onUpdateStatus,
    required this.onUpdateSeverity,
    required this.onApplyRefund,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titleStyle = theme.textTheme.titleMedium?.copyWith(
      color: Colors.black87,
      fontWeight: FontWeight.w700,
    );
    final labelStyle = theme.textTheme.bodySmall?.copyWith(
      color: Colors.black54,
      letterSpacing: 0.2,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Report ${report.id.substring(0, 6).toUpperCase()}…',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Booking ${report.bookingId} • Raised ${_formatDate(report.createdAt)}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withOpacity(0.85),
            ),
          ),
          const SizedBox(height: 22),
          _InfoCard(
            title: 'Summary',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Type', style: labelStyle),
                const SizedBox(height: 4),
                Text(report.type, style: titleStyle),
                const SizedBox(height: 18),
                Text('Description', style: labelStyle),
                const SizedBox(height: 4),
                Text(
                  report.description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _InfoCard(
            title: 'Status & severity',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _StatusChip(
                      label: 'Open',
                      active: report.status == 'open',
                      color: colorLightRed,
                      onTap: () => onUpdateStatus('open'),
                    ),
                    _StatusChip(
                      label: 'Reviewing',
                      active: report.status == 'reviewing',
                      color: colorGold,
                      onTap: () => onUpdateStatus('reviewing'),
                    ),
                    _StatusChip(
                      label: 'Closed',
                      active: report.status == 'closed',
                      color: colorLightGreen,
                      onTap: () => onUpdateStatus('closed'),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text('Severity', style: labelStyle),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _SeverityPill(
                      label: 'Low',
                      active: report.severity == 'low',
                      onTap: () => onUpdateSeverity('low'),
                    ),
                    const SizedBox(width: 10),
                    _SeverityPill(
                      label: 'Medium',
                      active: report.severity == 'medium',
                      onTap: () => onUpdateSeverity('medium'),
                    ),
                    const SizedBox(width: 10),
                    _SeverityPill(
                      label: 'High',
                      active: report.severity == 'high',
                      onTap: () => onUpdateSeverity('high'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _InfoCard(
            title: 'Refund & actions',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Refund applied: ${report.refundAmount.toStringAsFixed(2)} credits',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: refundController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Refund amount (credits)',
                    hintText: 'Enter amount, e.g. 25.50',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: loading
                            ? null
                            : () {
                                final amount =
                                    double.tryParse(refundController.text);
                                if (amount == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text('Enter a valid amount.')),
                                  );
                                  return;
                                }
                                onApplyRefund(report.bookingId, amount);
                                refundController.clear();
                              },
                        icon: const Icon(Icons.payments_outlined),
                        label: const Text('Apply refund'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorGold,
                          foregroundColor: colorDarkGray,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: loading
                            ? null
                            : () =>
                                _confirmSuspend(context, report.againstUserId),
                        icon: const Icon(Icons.block, color: colorLightRed),
                        label: const Text('Suspend user'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colorLightRed,
                          side: const BorderSide(color: colorLightRed),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _confirmSuspend(BuildContext context, String userId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Suspend user'),
          content: const Text('The user will be suspended from the platform.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Suspend'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await ReportService.instance.suspendUser(userId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User suspended.')),
        );
      }
    }
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _InfoCard({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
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
              color: colorDarkGray,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  const _StatusChip({
    required this.label,
    required this.active,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: active,
      onSelected: (_) => onTap(),
      selectedColor: color.withOpacity(0.18),
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: active ? color : colorDarkGray,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _SeverityPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _SeverityPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: active ? colorMainSkyBlue.withOpacity(0.15) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: active ? colorMainSkyBlue : Colors.black12,
              width: 1.2,
            ),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: colorMainSkyBlue.withOpacity(0.25),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: active ? colorMainSkyBlue : colorDarkGray,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
