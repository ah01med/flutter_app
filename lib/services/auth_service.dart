// Authentication service for Firebase Auth (affordability, trust, coordination)

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:belajarhub/models/user_model.dart';
import 'package:belajarhub/utils/constants.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  Future<UserModel?> signInWithEmail(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
      final user = cred.user;
      if (user == null) return null;
      return await getCurrentUserProfile();
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapAuthError(e));
    }
  }

  Future<UserModel?> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
    required UserRole role,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      final user = cred.user;
      if (user == null) return null;
      await user.updateDisplayName(displayName);
      final model = UserModel(
        uid: user.uid,
        email: email,
        displayName: displayName,
        role: role,
        verified: user.emailVerified,
        photoUrl: user.photoURL,
        createdAt: DateTime.now(),
      );
      await _db.collection(colUsers).doc(user.uid).set(model.toJson(), SetOptions(merge: true));
      return model;
    } on FirebaseAuthException catch (e) {
      await _auth.currentUser?.delete().catchError((_) {});
      throw Exception(_mapAuthError(e));
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<UserModel?> getCurrentUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final snap = await _db.collection(colUsers).doc(user.uid).get();
    if (snap.exists && snap.data() != null) {
      return UserModel.fromJson(snap.data()!);
    }
    return UserModel.fromFirebaseUser(user);
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return AppStrings.errInvalidEmail;
      case 'user-disabled':
        return AppStrings.errUserDisabled;
      case 'user-not-found':
        return AppStrings.errUserNotFound;
      case 'wrong-password':
        return AppStrings.errWrongPassword;
      case 'email-already-in-use':
        return AppStrings.errEmailInUse;
      case 'weak-password':
        return AppStrings.errWeakPassword;
      case 'network-request-failed':
        return AppStrings.errNetwork;
      default:
        return AppStrings.errUnknown;
    }
  }
}
