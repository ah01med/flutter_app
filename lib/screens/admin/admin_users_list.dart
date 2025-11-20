// lib/screens/admin/admin_users_list.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../services/admin_service.dart';
import '../../utils/constants.dart';
import 'admin_staff_form.dart';
import 'admin_user_detail.dart';

class AdminUsersListScreen extends StatefulWidget {
  const AdminUsersListScreen({super.key});

  @override
  State<AdminUsersListScreen> createState() => _AdminUsersListScreenState();
}

class _AdminUsersListScreenState extends State<AdminUsersListScreen> {
  String _role = 'learner'; // learner | tutor | admin

  String get _roleLabel {
    switch (_role) {
      case 'tutor':
        return 'Tutors';
      case 'admin':
        return 'Admins';
      default:
        return 'Learners';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdminsTab = _role == 'admin';

    return Scaffold(
      backgroundColor: colorLightGray,
      appBar: AppBar(
        backgroundColor: colorMainSkyBlue,
        foregroundColor: Colors.white,
        title: const Text('BelajarHub Admin'),
      ),
      body: Padding(
        padding: kScreenPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildTabChip('Learners', 'learner'),
                const SizedBox(width: 8),
                _buildTabChip('Tutors', 'tutor'),
                const SizedBox(width: 8),
                _buildTabChip('Admins', 'admin'),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: AdminService.instance.streamUsers(role: _role),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: Text('Failed to load users.'));
                  }

                  final docs = snapshot.data!.docs;
                  if (docs.isEmpty) {
                    return Center(
                      child: Text('No $_roleLabel accounts yet.'),
                    );
                  }

                  return ListView.separated(
                    itemCount: docs.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final data = docs[index].data();
                      final name = (data['displayName'] ?? 'Unnamed').toString();
                      final email = (data['email'] ?? 'no-email').toString();
                      final status = (data['status'] ?? 'active').toString();

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: status == 'blocked'
                              ? colorLightRed
                              : colorMainSkyBlue,
                          child: const Icon(Icons.person_outline,
                              color: Colors.white),
                        ),
                        title: Text(name),
                        subtitle: Text('$email • $status'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => AdminUserDetailScreen(
                                userId: docs[index].id,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: isAdminsTab
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AdminStaffFormScreen()),
                );
              },
              backgroundColor: colorMainSkyBlue,
              icon: const Icon(Icons.add),
              label: const Text('Add staff'),
            )
          : null,
    );
  }

  Widget _buildTabChip(String label, String value) {
    final bool selected = _role == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: colorMainSkyBlue.withOpacity(0.2),
      labelStyle: TextStyle(
        color: selected ? colorMainSkyBlue : colorDarkGray,
      ),
      onSelected: (_) {
        setState(() => _role = value);
      },
    );
  }
}
