import 'package:belajarhub/services/report_service.dart';
import 'package:belajarhub/utils/constants.dart';
import 'package:belajarhub/utils/theme.dart';
import 'package:flutter/material.dart';

class ReportFormScreen extends StatefulWidget {
  const ReportFormScreen({
    super.key,
    required this.bookingId,
    required this.raisedById,
    required this.againstUserId,
    this.bookingSummary,
    this.otherUserName,
  });

  final String bookingId;
  final String raisedById;
  final String againstUserId;
  final String? bookingSummary;
  final String? otherUserName;

  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _refundController = TextEditingController();

  final List<String> _reportTypes = const [
    'No show',
    'Unprepared session',
    'Inappropriate behaviour',
    'Payment issue',
    'Other',
  ];

  final List<String> _severityOptions = const ['low', 'medium', 'high'];

  String? _selectedType;
  String _selectedSeverity = 'low';
  bool _submitting = false;

  @override
  void dispose() {
    _descriptionController.dispose();
    _refundController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      final refund = double.tryParse(_refundController.text.trim()) ?? 0;
      await ReportService.instance.submitReport(
        bookingId: widget.bookingId,
        raisedById: widget.raisedById,
        againstUserId: widget.againstUserId,
        type: _selectedType!,
        description: _descriptionController.text.trim(),
        severity: _selectedSeverity,
        refundAmount: refund,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Report submitted for review.')),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to submit report: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titleName = widget.otherUserName ?? 'the other party';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Submit a Report'),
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
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 18,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'We\'re here to help',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: colorDarkGray,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tell us what happened with $titleName so our team can support you quickly.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorDarkGray.withOpacity(0.7),
                      ),
                    ),
                    if (widget.bookingSummary != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: colorLightGray,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          widget.bookingSummary!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorDarkGray,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    Text(
                      'Report type',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorDarkGray,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _reportTypes
                          .map(
                            (type) => ChoiceChip(
                              label: Text(type),
                              selected: _selectedType == type,
                              onSelected: (selected) {
                                setState(() {
                                  _selectedType = selected ? type : null;
                                });
                              },
                              labelStyle: TextStyle(
                                color: _selectedType == type
                                    ? Colors.white
                                    : colorDarkGray,
                              ),
                              selectedColor: theme.colorScheme.primary,
                              backgroundColor: colorLightGray,
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 8),
                    if (_selectedType == null)
                      Text(
                        'Select a report type',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    const SizedBox(height: 24),
                    Text(
                      'Severity',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorDarkGray,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: _severityOptions
                          .map(
                            (severity) => FilterChip(
                              label: Text(severity.toUpperCase()),
                              selected: _selectedSeverity == severity,
                              onSelected: (_) {
                                setState(() => _selectedSeverity = severity);
                              },
                              selectedColor: theme.colorScheme.primary,
                              checkmarkColor: Colors.white,
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _descriptionController,
                      minLines: 5,
                      maxLines: 7,
                      decoration: const InputDecoration(
                        labelText: 'Describe the issue',
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please describe the issue';
                        }
                        if (value.trim().length < 20) {
                          return 'Share at least 20 characters to help us review.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _refundController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Refund amount (optional)',
                        hintText: '0.00',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _submitting || _selectedType == null
                            ? null
                            : _submit,
                        icon: _submitting
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.flag),
                        label: Text(
                            _submitting ? 'Submitting...' : 'Submit report'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
