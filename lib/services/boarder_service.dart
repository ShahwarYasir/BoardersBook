import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'auth_service.dart';

/// Tracks which hostel (if any) the logged-in user is a verified boarder of.
/// Verification needs the hostel's secret code, which the Firestore security
/// rules check, so the app cannot fake it.
class BoarderService extends ChangeNotifier {
  static final BoarderService instance = BoarderService._();

  BoarderService._() {
    _authSub = AuthService.instance.authChanges.listen(_onUser);
  }

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  // ignore: unused_field
  StreamSubscription<User?>? _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _docSub;
  String? _hostelId;

  String? get hostelId => _hostelId;
  bool get isVerified => _hostelId != null;
  bool isBoarderOf(String hostelId) => _hostelId == hostelId;

  void _onUser(User? user) {
    _docSub?.cancel();
    _docSub = null;
    _hostelId = null;
    notifyListeners();
    if (user == null) return;

    _docSub = _db.collection('verified_boarders').doc(user.uid).snapshots().listen(
      (snap) {
        final id = snap.data()?['hostelId'];
        _hostelId = id is String ? id : null;
        notifyListeners();
      },
      onError: (e) => debugPrint('Boarder listener error: $e'),
    );
  }

  /// Returns null on success, or an error message to show the user.
  Future<String?> verify(String hostelId, String code) async {
    final user = AuthService.instance.currentUser;
    if (user == null) return 'Please log in first.';

    final cleaned = code.trim().toUpperCase();
    if (cleaned.isEmpty) return 'Please enter the hostel code.';

    try {
      await _db.collection('verified_boarders').doc(user.uid).set({
        'hostelId': hostelId,
        'code': cleaned,
        'verifiedAt': FieldValue.serverTimestamp(),
      });
      _hostelId = hostelId;
      notifyListeners();
      return null;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        return 'That code is not correct for this hostel.';
      }
      return 'Could not verify: ${e.message ?? e.code}';
    } catch (e) {
      return 'Could not verify: $e';
    }
  }

  Future<void> leave() async {
    final user = AuthService.instance.currentUser;
    if (user == null) return;
    await _db.collection('verified_boarders').doc(user.uid).delete();
    _hostelId = null;
    notifyListeners();
  }
}
