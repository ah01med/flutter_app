// lib/screens/admin/admin_user_detail.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../services/admin_service.dart';
import '../../utils/constants.dart';

class AdminUserDetailScreen extends StatefulWidget {
  final String userId;

  const AdminUserDetailScreen({super.key, required this.userId});

  @override
  State<AdminUserDetailScreen> createState() => _AdminUserDetailScreenState();
}

class _AdminUserDetailScreenState extends State<AdminUserDetailScreen> {
  String? _selectedStatus;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User detail'),
        backgroundColor: colorMainSkyBlue,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: AdminService.instance.streamUserById(widget.userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('User not found.'));
          }

          final data = snapshot.data!.data() ?? {};
          final name = (data['displayName'] ?? 'Unnamed') as String;
          final email = (data['email'] ?? 'no-email') as String;
          final role = (data['role'] ?? '-') as String;
          final status = (data['status'] ?? 'active') as String;
          final createdAtStr = (data['createdAt'] ?? '').toString();

          _selectedStatus ??= status;

          return Padding(
            padding: kScreenPadding,
            child: ListView(
              children: [
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: colorMainSkyBlue,
                    child: Icon(Icons.person_outline, color: Colors.white),
                  ),
                  title: Text(name),
                  subtitle: Text(email),
                ),
                const SizedBox(height: 16),
                _infoRow('Role', role),
                _infoRow('Status', status),
                _infoRow('Created at', createdAtStr),
                const SizedBox(height: 24),

                // Status dropdown (block/unblock)
                const Text(
                  'Account status',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedStatus,
                  items: const [
                    DropdownMenuItem(
                      value: 'active',
                      child: Text('Active'),
                    ),
                    DropdownMenuItem(
                      value: 'blocked',
                      child: Text('Blocked'),
                    ),
                  ],
                  onChanged: (v) {
                    setState(() {
                      _selectedStatus = v;
                    });
                  },
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorMainSkyBlue,
                    minimumSize: const Size.fromHeight(44),
                  ),
                  onPressed: () async {
                    final status = _selectedStatus ?? 'active';
                    await AdminService.instance.updateUserStatus(
                      userId: widget.userId,
                      status: status,
                    );
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('User status updated.'),
                        ),
                      );
                    }
                  },
                  child: const Text('Save status'),
                ),
                const SizedBox(height: 24),

                // Activity summary
                const Text(
                  'Activity summary',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                FutureBuilder<Map<String, int>>(
                  future: AdminService.instance.fetchUserHistory(widget.userId),
                  builder: (context, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    if (!snap.hasData) {
                      return const Text('Could not load activity.');
                    }
                    final h = snap.data!;
                    return Column(
                      children: [
                        _infoRow('Bookings as learner',
                            h['learnerBookings'].toString()),
                        _infoRow(
                            'Bookings as tutor', h['tutorBookings'].toString()),
                        _infoRow(
                            'Reports filed', h['filedReports'].toString()),
                        _infoRow('Reports received',
                            h['receivedReports'].toString()),
                      ],
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(value),
          ),
        ],
      ),
    );
  }
}
