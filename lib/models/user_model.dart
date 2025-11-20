// User model for BelajarHub (affordability, trust, coordination)

import 'package:firebase_auth/firebase_auth.dart';
import 'package:belajarhub/utils/constants.dart';

class UserModel {
  final String uid;
  final String email;
  final String displayName;
  final UserRole role;
  final bool verified;
  final String? photoUrl;
  final DateTime? createdAt;
  final bool isTutor;
  final String bio;
  final List<String> subjects;
  final double hourlyRate;
  final List<String> languages;
  final String profileImageUrl;
  final String verificationDocUrl;

  const UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
    required this.verified,
    this.photoUrl,
    this.createdAt,
    this.isTutor = false,
    this.bio = '',
    this.subjects = const [],
    this.hourlyRate = 0,
    this.languages = const [],
    this.profileImageUrl = '',
    this.verificationDocUrl = '',
  });

  UserModel copyWith({
    String? uid,
    String? email,
    String? displayName,
    UserRole? role,
    bool? verified,
    String? photoUrl,
    DateTime? createdAt,
    bool? isTutor,
    String? bio,
    List<String>? subjects,
    double? hourlyRate,
    List<String>? languages,
    String? profileImageUrl,
    String? verificationDocUrl,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      verified: verified ?? this.verified,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
      isTutor: isTutor ?? this.isTutor,
      bio: bio ?? this.bio,
      subjects: subjects ?? this.subjects,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      languages: languages ?? this.languages,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      verificationDocUrl: verificationDocUrl ?? this.verificationDocUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'role': role.name,
      'verified': verified,
      'photoUrl': photoUrl,
      'createdAt': createdAt?.toIso8601String(),
      'isTutor': isTutor,
      'bio': bio,
      'subjects': subjects,
      'hourlyRate': hourlyRate,
      'languages': languages,
      'profileImageUrl': profileImageUrl,
      'verificationDocUrl': verificationDocUrl,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] as String,
      email: json['email'] as String,
      displayName: (json['displayName'] ?? '') as String,
      role: _parseRole(json['role']),
      verified: (json['verified'] ?? false) as bool,
      photoUrl: json['photoUrl'] as String?,
      createdAt: _parseDate(json['createdAt']),
      isTutor: (json['isTutor'] ?? false) as bool,
      bio: (json['bio'] ?? '') as String,
      subjects: _parseStringList(json['subjects']),
      hourlyRate: (json['hourlyRate'] as num?)?.toDouble() ?? 0,
      languages: _parseStringList(json['languages']),
      profileImageUrl: (json['profileImageUrl'] ?? '') as String,
      verificationDocUrl: (json['verificationDocUrl'] ?? '') as String,
    );
  }

  static UserRole _parseRole(dynamic value) {
    if (value is String) {
      switch (value) {
        case 'learner':
          return UserRole.learner;
        case 'tutor':
          return UserRole.tutor;
        case 'admin':
          return UserRole.admin;
      }
    }
    return UserRole.learner;
  }

  static DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    if (v is String) return DateTime.tryParse(v);
    return null;
  }

  factory UserModel.fromFirebaseUser(User user) {
    return UserModel(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? '',
      role: UserRole.learner,
      verified: user.emailVerified,
      photoUrl: user.photoURL,
      createdAt: DateTime.now(),
    );
  }

  static List<String> _parseStringList(dynamic value) {
    if (value is List) {
      return value.whereType<String>().toList();
    }
    return const [];
  }
}
