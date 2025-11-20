import 'package:belajarhub/services/tutor_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:belajarhub/utils/constants.dart';
import 'package:belajarhub/utils/theme.dart';

class TutorAvailabilityScreen extends StatefulWidget {
  const TutorAvailabilityScreen({super.key});

  @override
  State<TutorAvailabilityScreen> createState() =>
      _TutorAvailabilityScreenState();
}

class _TutorAvailabilityScreenState extends State<TutorAvailabilityScreen> {
  final List<String> _daysOfWeek = const [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  String _selectedDay = 'Monday';
  final TextEditingController _startController = TextEditingController();
  final TextEditingController _endController = TextEditingController();

  bool _adding = false;

  @override
  void dispose() {
    _startController.dispose();
    _endController.dispose();
    super.dispose();
  }

  Future<void> _selectTime(TextEditingController controller) async {
    final now = TimeOfDay.now();
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: now.hour, minute: (now.minute ~/ 5) * 5),
    );
    if (picked != null) {
      controller.text = picked.format(context);
      final hh = picked.hour.toString().padLeft(2, '0');
      final mm = picked.minute.toString().padLeft(2, '0');
      controller.text = '$hh:$mm';
    }
  }

  bool _isValidTimeFormat(String value) {
    final reg = RegExp(r'^[0-2][0-9]:[0-5][0-9]?$');
    return reg.hasMatch(value);
  }

  int _parseMinutes(String time) {
    final parts = time.split(':');
    final hour = int.tryParse(parts[0]) ?? 0;
    final minute = int.tryParse(parts[1]) ?? 0;
    return hour * 60 + minute;
  }

  Future<void> _addSlot() async {
    final start = _startController.text.trim();
    final end = _endController.text.trim();

    if (!_isValidTimeFormat(start) || !_isValidTimeFormat(end)) {
      _showSnackBar('Enter valid start and end times (HH:mm).');
      return;
    }

    if (_parseMinutes(start) >= _parseMinutes(end)) {
      _showSnackBar('End time must be after start time.');
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showSnackBar('No authenticated user.');
      return;
    }

    setState(() => _adding = true);

    try {
      final slot = AvailabilitySlot(
        id: '',
        day: _selectedDay,
        startTime: start,
        endTime: end,
      );
      await TutorService.instance.addAvailabilitySlot(user.uid, slot);
      _startController.clear();
      _endController.clear();
    } catch (e) {
      _showSnackBar('Failed to add slot: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => _adding = false);
      }
    }
  }

  Future<void> _deleteSlot(String slotId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showSnackBar('No authenticated user.');
      return;
    }
    try {
      await TutorService.instance.deleteAvailabilitySlot(user.uid, slotId);
    } catch (e) {
      _showSnackBar('Failed to delete slot: ${e.toString()}');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorMainSkyBlue,
        title: const Text('Manage Availability'),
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
        child: user == null
            ? const Center(
                child: Text(
                  'Please sign in to manage availability.',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600),
                ),
              )
            : Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: Column(
                  children: [
                    _AvailabilityForm(
                      selectedDay: _selectedDay,
                      daysOfWeek: _daysOfWeek,
                      startController: _startController,
                      endController: _endController,
                      adding: _adding,
                      onDayChanged: (value) =>
                          setState(() => _selectedDay = value),
                      onAddSlot: _addSlot,
                      onPickStart: () => _selectTime(_startController),
                      onPickEnd: () => _selectTime(_endController),
                    ),
                    const SizedBox(height: 24),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 14,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 18),
                        child: StreamBuilder<List<AvailabilitySlot>>(
                          stream:
                              TutorService.instance.getAvailability(user.uid),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                  child: CircularProgressIndicator());
                            }
                            if (snapshot.hasError) {
                              return Center(
                                child: Text('Error: ${snapshot.error}'),
                              );
                            }
                            final slots = snapshot.data ?? [];
                            if (slots.isEmpty) {
                              return const Center(
                                child: Text(
                                  'No availability slots yet.',
                                  style: TextStyle(
                                    color: colorLightBlue,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              );
                            }
                            return ListView.separated(
                              itemBuilder: (context, index) {
                                final slot = slots[index];
                                return Container(
                                  decoration: BoxDecoration(
                                    color: colorLightGray,
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 14,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              slot.day,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                    color: colorDarkGray,
                                                  ),
                                            ),
                                            const SizedBox(height: 6),
                                            Row(
                                              children: [
                                                const Icon(Icons.schedule,
                                                    size: 18,
                                                    color: colorMainSkyBlue),
                                                const SizedBox(width: 6),
                                                Text(
                                                  '${slot.startTime} - ${slot.endTime}',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodyMedium
                                                      ?.copyWith(
                                                          color:
                                                              colorLightBlue),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline,
                                            color: colorLightRed),
                                        onPressed: () => _deleteSlot(slot.id),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 14),
                              itemCount: slots.length,
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _AvailabilityForm extends StatelessWidget {
  const _AvailabilityForm({
    required this.selectedDay,
    required this.daysOfWeek,
    required this.startController,
    required this.endController,
    required this.adding,
    required this.onDayChanged,
    required this.onAddSlot,
    required this.onPickStart,
    required this.onPickEnd,
  });

  final String selectedDay;
  final List<String> daysOfWeek;
  final TextEditingController startController;
  final TextEditingController endController;
  final bool adding;
  final ValueChanged<String> onDayChanged;
  final VoidCallback onAddSlot;
  final VoidCallback onPickStart;
  final VoidCallback onPickEnd;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Add Availability Slot',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: colorDarkGray,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: selectedDay,
            items: daysOfWeek
                .map(
                  (day) => DropdownMenuItem(
                    value: day,
                    child: Text(day),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) onDayChanged(value);
            },
            decoration: InputDecoration(
              labelText: 'Day of Week',
              filled: true,
              fillColor: colorLightGray.withOpacity(0.35),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide:
                    const BorderSide(color: colorMainSkyBlue, width: 1.4),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _TimeField(
                  controller: startController,
                  label: 'Start Time (HH:mm)',
                  onTap: onPickStart,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _TimeField(
                  controller: endController,
                  label: 'End Time (HH:mm)',
                  onTap: onPickEnd,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: adding ? null : onAddSlot,
              style: ElevatedButton.styleFrom(
                backgroundColor: colorMainSkyBlue,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                elevation: 4,
              ),
              child: adding
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.black),
                    )
                  : const Text(
                      'Add Slot',
                      style: TextStyle(
                          color: Colors.black, fontWeight: FontWeight.w600),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeField extends StatelessWidget {
  const _TimeField({
    required this.controller,
    required this.label,
    required this.onTap,
  });

  final TextEditingController controller;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      readOnly: true,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: colorLightGray.withOpacity(0.35),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: colorMainSkyBlue, width: 1.4),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      ),
      onTap: onTap,
    );
  }
}
