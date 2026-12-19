import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  bool get isLoggedIn => _auth.currentUser != null;
  Stream<User?> get authChanges => _auth.authStateChanges();

  /// Name shown on reviews: the real name, or "Anonymous boarder" for guests.
  String get displayName {
    final name = _auth.currentUser?.displayName;
    if (name != null && name.trim().isNotEmpty) return name;
    return 'Anonymous boarder';
  }

  /// Two-letter initials for review avatars ("AB" for guests).
  String get initials {
    final name = displayName;
    if (name == 'Anonymous boarder') return 'AB';
    final parts = name.trim().split(RegExp(r'\s+'));
    final first = parts.first.isNotEmpty ? parts.first[0] : '?';
    final second = parts.length > 1 && parts[1].isNotEmpty ? parts[1][0] : '';
    return (first + second).toUpperCase();
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await cred.user?.updateDisplayName(name.trim());
      await _db.collection('users').doc(cred.user!.uid).set({
        'name': name.trim(),
        'email': email.trim(),
        'createdAt': FieldValue.serverTimestamp(),
        'favorites': <String>[],
      });
    } on FirebaseAuthException catch (e) {
      throw _friendly(e);
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _friendly(e);
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _friendly(e);
    }
  }

  /// Signs in with Google. Returns true when signed in, or false if the
  /// user closed the Google window without choosing an account.
  Future<bool> signInWithGoogle() async {
    try {
      final provider = GoogleAuthProvider()
        ..addScope('email')
        ..setCustomParameters({'prompt': 'select_account'});
      final UserCredential cred = kIsWeb
          ? await _auth.signInWithPopup(provider)
          : await _auth.signInWithProvider(provider);
      final user = cred.user;
      if (user == null) return false;

      if (cred.additionalUserInfo?.isNewUser ?? false) {
        await _db.collection('users').doc(user.uid).set({
          'name': user.displayName ?? '',
          'email': user.email ?? '',
          'createdAt': FieldValue.serverTimestamp(),
          'favorites': <String>[],
        }, SetOptions(merge: true));
      }
      return true;
    } on FirebaseAuthException catch (e) {
      const cancelled = {
        'popup-closed-by-user',
        'cancelled-popup-request',
        'canceled',
        'web-context-canceled',
        'web-context-cancelled',
      };
      if (cancelled.contains(e.code)) return false;
      throw _friendly(e);
    }
  }

  Future<void> signOut() => _auth.signOut();

  String _friendly(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'That email address looks wrong.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'account-exists-with-different-credential':
        return 'An account with this email already exists. Log in with your password instead.';
      case 'popup-blocked':
        return 'The Google window was blocked. Allow pop-ups and try again.';
      case 'operation-not-allowed':
        return 'Google sign-in is not enabled yet.';
      case 'network-request-failed':
        return 'No internet connection.';
      default:
        return e.message ?? 'Something went wrong. Try again.';
    }
  }
}
