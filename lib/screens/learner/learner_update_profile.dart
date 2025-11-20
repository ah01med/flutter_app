import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:belajarhub/utils/constants.dart';
import 'package:belajarhub/utils/theme.dart';
import 'package:belajarhub/services/firestore_service.dart';
import 'package:belajarhub/models/user_model.dart';

class LearnerUpdateProfileScreen extends StatefulWidget {
  const LearnerUpdateProfileScreen({super.key});

  @override
  State<LearnerUpdateProfileScreen> createState() =>
      _LearnerUpdateProfileScreenState();
}

class _LearnerUpdateProfileScreenState
    extends State<LearnerUpdateProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _name = TextEditingController();
  final TextEditingController _bio = TextEditingController();
  final TextEditingController _languages = TextEditingController();

  bool _loading = true;
  bool _saving = false;

  UserModel? _user;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final user = await FirestoreService().fetchUserById(uid);

    if (user != null) {
      _user = user;
      _name.text = user.displayName;
      _bio.text = user.bio;
      _languages.text = user.languages.join(", ");
    }

    setState(() => _loading = false);
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final updated = _user!.copyWith(
      displayName: _name.text.trim(),
      bio: _bio.text.trim(),
      languages: _languages.text
          .split(",")
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
    );

    await FirestoreService().upsertUser(updated);

    if (!mounted) return;
    setState(() => _saving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Profile updated successfully!"),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Update Profile"),
        backgroundColor: gradientStart,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [gradientStart, gradientMiddle, gradientEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: kScreenPadding,
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _name,
                    style: const TextStyle(color: Colors.white),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? "Enter name" : null,
                    decoration: _input("Full Name"),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _bio,
                    style: const TextStyle(color: Colors.white),
                    maxLines: 3,
                    decoration: _input("Bio (optional)"),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _languages,
                    style: const TextStyle(color: Colors.white),
                    decoration: _input("Languages (comma separated)"),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black87,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18)),
                    ),
                    onPressed: _saving ? null : _saveProfile,
                    child: _saving
                        ? const CircularProgressIndicator()
                        : const Text(
                            "Save Changes",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _input(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white70),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.white54),
        borderRadius: BorderRadius.circular(12),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.white),
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}
