import 'package:flutter/material.dart';

import 'package:belajarhub/models/user_model.dart';
import 'package:belajarhub/services/tutor_service.dart';
import 'package:belajarhub/utils/constants.dart';
import 'package:belajarhub/utils/file_upload_helper.dart';
import 'package:belajarhub/utils/theme.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TutorProfileSetupScreen extends StatefulWidget {
  const TutorProfileSetupScreen({super.key});

  @override
  State<TutorProfileSetupScreen> createState() =>
      _TutorProfileSetupScreenState();
}

class _TutorProfileSetupScreenState extends State<TutorProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _bioController = TextEditingController();
  final _hourlyRateController = TextEditingController();

  final List<String> _subjectOptions = const [
    'Math',
    'Programming',
    'Physics',
    'Chemistry',
    'Biology',
    'English',
  ];

  final List<String> _languageOptions = const [
    'English',
    'Malay',
    'Arabic',
    'Mandarin',
    'Tamil',
  ];

  final List<String> _selectedSubjects = [];
  final List<String> _selectedLanguages = [];

  String? _profileImageUrl;
  String? _verificationFileUrl;
  String? _verificationFileName;
  bool _saving = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _bioController.dispose();
    _hourlyRateController.dispose();
    super.dispose();
  }

  Future<void> _pickProfileImage() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showSnackBar('No authenticated user found.');
      return;
    }
    final url = await FileUploadHelper.instance.pickProfileImage(user.uid);
    if (!mounted) return;
    if (url != null) {
      setState(() {
        _profileImageUrl = url;
      });
    }
  }

  Future<void> _pickVerificationDocument() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showSnackBar('No authenticated user found.');
      return;
    }
    final url = await FileUploadHelper.instance.pickVerificationPdf(user.uid);
    if (!mounted) return;
    if (url != null) {
      setState(() {
        _verificationFileUrl = url;
        _verificationFileName = 'Verification Document.pdf';
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSubjects.isEmpty) {
      _showSnackBar('Select at least one subject.');
      return;
    }
    final hourlyRate = double.tryParse(_hourlyRateController.text.trim()) ?? 0;
    if (hourlyRate <= 0) {
      _showSnackBar('Enter a valid hourly rate.');
      return;
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showSnackBar('No authenticated user found.');
      return;
    }

    setState(() => _saving = true);

    try {
      final profileImageUrl = _profileImageUrl ?? user.photoURL ?? '';
      final verificationUrl = _verificationFileUrl ?? '';

      final tutor = UserModel(
        uid: user.uid,
        email: user.email ?? '',
        displayName: _fullNameController.text.trim(),
        role: UserRole.tutor,
        verified: user.emailVerified,
        photoUrl: profileImageUrl.isNotEmpty ? profileImageUrl : user.photoURL,
        createdAt: DateTime.now(),
        isTutor: true,
        bio: _bioController.text.trim(),
        subjects: List<String>.from(_selectedSubjects),
        hourlyRate: hourlyRate,
        languages: List<String>.from(_selectedLanguages),
        profileImageUrl: profileImageUrl,
        verificationDocUrl: verificationUrl,
      );

      await TutorService.instance.saveTutorProfile(tutor);
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, routeTutor);
    } catch (e) {
      if (!mounted) return;
      _showSnackBar('Failed to save profile: ${e.toString()}');
    } finally {
      if (!mounted) return;
      setState(() => _saving = false);
    }
  }

  void _toggleSelection(List<String> list, String value) {
    setState(() {
      if (list.contains(value)) {
        list.remove(value);
      } else {
        list.add(value);
      }
    });
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorMainSkyBlue,
        title: const Text('Tutor Profile Setup'),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [gradientStart, gradientMiddle, gradientEnd],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          AbsorbPointer(
            absorbing: _saving,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Form(
                key: _formKey,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 18,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 54,
                              backgroundColor: colorLightGray,
                              backgroundImage: _profileImageUrl != null
                                  ? NetworkImage(_profileImageUrl!)
                                  : null,
                              child: _profileImageUrl == null
                                  ? const Icon(Icons.person,
                                      size: 48, color: colorMainSkyBlue)
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            TextButton.icon(
                              onPressed: _pickProfileImage,
                              icon: const Icon(Icons.photo_camera,
                                  color: colorMainSkyBlue),
                              label: const Text(
                                'Add Photo',
                                style: TextStyle(
                                    color: colorMainSkyBlue,
                                    fontWeight: FontWeight.w600),
                              ),
                              style: TextButton.styleFrom(
                                foregroundColor: colorMainSkyBlue,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20)),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      _SectionLabel('Professional Details'),
                      const SizedBox(height: 12),
                      _StyledField(
                        controller: _fullNameController,
                        label: 'Full Name',
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? 'Full name is required.'
                                : null,
                      ),
                      const SizedBox(height: 16),
                      _StyledField(
                        controller: _bioController,
                        label: 'Bio',
                        maxLines: 4,
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? 'Bio is required.'
                                : null,
                      ),
                      const SizedBox(height: 20),
                      _SectionLabel('Subjects'),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _subjectOptions
                            .map(
                              (subject) => ChoiceChip(
                                label: Text(subject),
                                selected: _selectedSubjects.contains(subject),
                                onSelected: (_) => _toggleSelection(
                                    _selectedSubjects, subject),
                                selectedColor: colorMainSkyBlue,
                                labelStyle: TextStyle(
                                  color: _selectedSubjects.contains(subject)
                                      ? Colors.white
                                      : colorDarkGray,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 20),
                      _StyledField(
                        controller: _hourlyRateController,
                        label: 'Hourly Rate (RM)',
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? 'Hourly rate is required.'
                                : null,
                      ),
                      const SizedBox(height: 20),
                      _SectionLabel('Languages'),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _languageOptions
                            .map(
                              (language) => FilterChip(
                                label: Text(language),
                                selected: _selectedLanguages.contains(language),
                                onSelected: (_) => _toggleSelection(
                                    _selectedLanguages, language),
                                selectedColor: colorLightBlue,
                                checkmarkColor: Colors.white,
                                labelStyle: TextStyle(
                                  color: _selectedLanguages.contains(language)
                                      ? Colors.white
                                      : colorDarkGray,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 24),
                      OutlinedButton.icon(
                        onPressed: _pickVerificationDocument,
                        icon: const Icon(Icons.upload_file,
                            color: colorMainSkyBlue),
                        label: const Text(
                          'Upload Verification Document (Optional)',
                          style: TextStyle(
                              color: colorMainSkyBlue,
                              fontWeight: FontWeight.w600),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colorMainSkyBlue,
                          side: const BorderSide(
                              color: colorMainSkyBlue, width: 1.3),
                          padding: const EdgeInsets.symmetric(
                              vertical: 14, horizontal: 18),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18)),
                        ),
                      ),
                      if (_verificationFileName != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _verificationFileName!,
                          style: const TextStyle(
                              fontStyle: FontStyle.italic,
                              color: colorLightBlue),
                        ),
                      ],
                      const SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _saving ? null : _saveProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorMainSkyBlue,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18)),
                            elevation: 4,
                          ),
                          child: const Text('Save Profile'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_saving)
            Container(
              color: Colors.black38,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: colorDarkGray,
            fontWeight: FontWeight.w700,
          ),
    );
  }
}

class _StyledField extends StatelessWidget {
  const _StyledField({
    required this.controller,
    required this.label,
    this.validator,
    this.keyboardType,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines,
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
      style: Theme.of(context)
          .textTheme
          .bodyMedium
          ?.copyWith(color: colorDarkGray),
    );
  }
}
