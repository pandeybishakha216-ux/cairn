import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';

class UsernameTakenException implements Exception {}

class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? db})
      : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  Stream<User?> authStateChanges() => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<bool> isUsernameAvailable(String username) async {
    final doc = await _db
        .collection('usernames')
        .doc(username.trim().toLowerCase())
        .get();
    return !doc.exists;
  }

  /// Creates the account, reserves the username and creates the profile.
  /// If the profile can't be saved, the account is deleted again.
  Future<void> register({
    required String displayName,
    required String username,
    required String email,
    required String password,
    String experienceLevel = 'beginner',
  }) async {
    final usernameKey = username.trim().toLowerCase();

    if (!await isUsernameAvailable(usernameKey)) {
      throw UsernameTakenException();
    }

    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user!;

    try {
      await _db.runTransaction((tx) async {
        final usernameRef = _db.collection('usernames').doc(usernameKey);
        final snap = await tx.get(usernameRef);
        if (snap.exists) throw UsernameTakenException();

        tx.set(usernameRef, {'uid': user.uid});
        tx.set(
          _db.collection('users').doc(user.uid),
          AppUser(
            uid: user.uid,
            username: username.trim(),
            displayName: displayName.trim(),
              experienceLevel: experienceLevel,
          ).toMap(),
        );
      });
    } catch (_) {
      await user.delete();
      rethrow;
    }

    try {
      await user.updateDisplayName(displayName.trim());
      await user.sendEmailVerification();
    } catch (_) {}
  }

  Future<void> signOut() => _auth.signOut();
}

/// Turns any error into a message we can show the user.
String authErrorMessage(Object error) {
  if (error is UsernameTakenException) return 'That username is already taken.';
  if (error is FirebaseAuthException) {
    return switch (error.code) {
      'email-already-in-use' => 'An account already exists with this email.',
      'invalid-email' => 'That email address is not valid.',
      'weak-password' => 'That password is too weak.',
      'network-request-failed' => 'No internet connection. Please try again.',
      'too-many-requests' => 'Too many attempts. Please wait and try again.',
      'operation-not-allowed' =>
      'Email sign-up is not enabled in Firebase yet.',
      _ => error.message ?? 'Registration failed. Please try again.',
    };
  }
  if (error is FirebaseException && error.code == 'permission-denied') {
    return 'Permission denied. Check the Firestore security rules.';
  }
  return 'Something went wrong. Please try again.';
}