import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';

/// Saved hostels for the logged-in user, stored in users/{uid}.favorites.
/// Guests cannot save favorites.
class FavoritesStore extends ChangeNotifier {
  static final FavoritesStore instance = FavoritesStore._();

  FavoritesStore._() {
    _authSub = AuthService.instance.authChanges.listen(_onUser);
  }

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  // ignore: unused_field
  StreamSubscription<User?>? _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _docSub;
  Set<String> _ids = {};

  List<String> get ids => List.unmodifiable(_ids);
  bool isFavorite(String hostelId) => _ids.contains(hostelId);

  void _onUser(User? user) {
    _docSub?.cancel();
    _docSub = null;
    _ids = {};
    notifyListeners();
    if (user == null) return;

    _docSub = _db.collection('users').doc(user.uid).snapshots().listen(
      (snap) {
        final list = snap.data()?['favorites'];
        _ids = list is List ? list.map((e) => e.toString()).toSet() : {};
        notifyListeners();
      },
      onError: (e) => debugPrint('Favorites listener error: $e'),
    );
  }

  /// Toggles a favorite and returns a message for a snackbar.
  Future<String> toggle(String hostelId) async {
    final user = AuthService.instance.currentUser;
    if (user == null) return 'Log in to save favorites';

    final adding = !_ids.contains(hostelId);
    if (adding) {
      _ids.add(hostelId);
    } else {
      _ids.remove(hostelId);
    }
    notifyListeners();

    try {
      await _db.collection('users').doc(user.uid).set({
        'favorites': adding
            ? FieldValue.arrayUnion([hostelId])
            : FieldValue.arrayRemove([hostelId]),
      }, SetOptions(merge: true)).timeout(const Duration(seconds: 5),
          onTimeout: () {});
    } catch (e) {
      if (adding) {
        _ids.remove(hostelId);
      } else {
        _ids.add(hostelId);
      }
      notifyListeners();
      return 'Could not update favorites';
    }
    return adding ? 'Saved to favorites' : 'Removed from favorites';
  }
}
