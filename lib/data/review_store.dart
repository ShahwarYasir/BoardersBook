import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/hostel.dart';
import '../services/auth_service.dart';
import '../services/boarder_service.dart';
import 'mock_hostels.dart';

/// Holds the hostels shown in the app. Hostel details come from local mock
/// data; reviews are stored in Firestore under hostels/{id}/reviews and are
/// merged on top of the mock reviews in real time.
class ReviewStore extends ChangeNotifier {
  static final ReviewStore instance = ReviewStore._();

  ReviewStore._() {
    _base = {for (final h in mockHostels) h.id: h};
    _hostels = List<Hostel>.from(mockHostels);
    _listenToFirestore();
  }

  factory ReviewStore() => instance;

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  late final Map<String, Hostel> _base;
  late List<Hostel> _hostels;
  final Map<String, List<ReviewItem>> _remote = {};
  final List<StreamSubscription> _subs = [];

  List<Hostel> get hostels => List.unmodifiable(_hostels);

  Hostel? hostelById(String id) {
    try {
      return _hostels.firstWhere((h) => h.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Alias kept for backward compatibility.
  Hostel? getHostel(String id) => hostelById(id);

  void _listenToFirestore() {
    for (final id in _base.keys) {
      final sub = _db
          .collection('hostels')
          .doc(id)
          .collection('reviews')
          .orderBy('createdAt', descending: true)
          .snapshots()
          .listen((snap) {
        // Newest first. If a user somehow has several reviews for this
        // hostel (older test data), only their newest one is shown.
        final seen = <String>{};
        final items = <ReviewItem>[];
        for (final d in snap.docs) {
          final data = d.data();
          final uid = data['uid'];
          if (uid is String && !seen.add(uid)) continue;
          items.add(_fromDoc(data));
        }
        _remote[id] = items;
        _rebuild(id);
      }, onError: (e) => debugPrint('Review listener error ($id): $e'));
      _subs.add(sub);
    }
  }

  ReviewItem _fromDoc(Map<String, dynamic> d) {
    final ts = d['createdAt'];
    return ReviewItem(
      reviewerName: (d['reviewerName'] ?? 'Anonymous boarder') as String,
      initials: (d['initials'] ?? 'AB') as String,
      relativeDate: ts is Timestamp ? _relative(ts.toDate()) : 'Just now',
      overall: ((d['overall'] ?? 0) as num).toDouble(),
      cleanliness: ((d['cleanliness'] ?? 0) as num).toInt(),
      food: ((d['food'] ?? 0) as num).toInt(),
      security: ((d['security'] ?? 0) as num).toInt(),
      value: ((d['value'] ?? 0) as num).toInt(),
      comment: (d['comment'] ?? '') as String,
      verified: (d['verified'] ?? false) as bool,
    );
  }

  String _relative(DateTime t) {
    final diff = DateTime.now().difference(t);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hr ago';
    if (diff.inDays < 30) return '${diff.inDays} days ago';
    return '${t.day}/${t.month}/${t.year}';
  }

  /// Saves the review to Firestore. Each user has one review per hostel
  /// (the document id is their uid), so reviewing again updates it.
  /// The snapshot listener updates the UI.
  Future<void> addReview(String hostelId, ReviewItem review) async {
    final user = AuthService.instance.currentUser;
    if (user == null) {
      throw 'Please log in to write a review.';
    }
    final col =
        _db.collection('hostels').doc(hostelId).collection('reviews');

    // Clean up older reviews by this user that were saved with random ids.
    try {
      final older = await col.where('uid', isEqualTo: user.uid).get();
      for (final d in older.docs) {
        if (d.id != user.uid) await d.reference.delete();
      }
    } catch (e) {
      debugPrint('Old review cleanup skipped: $e');
    }

    await col.doc(user.uid).set({
      'reviewerName': review.reviewerName,
      'initials': review.initials,
      'uid': user.uid,
      'overall': review.overall,
      'cleanliness': review.cleanliness,
      'food': review.food,
      'security': review.security,
      'value': review.value,
      'comment': review.comment,
      'verified': BoarderService.instance.isBoarderOf(hostelId),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Rebuilds one hostel: Firestore reviews (newest first) + original mock
  /// reviews, then recalculates the averages and category breakdown.
  void _rebuild(String id) {
    final base = _base[id];
    final index = _hostels.indexWhere((h) => h.id == id);
    if (base == null || index == -1) return;

    final all = [...(_remote[id] ?? const <ReviewItem>[]), ...base.reviews];
    if (all.isEmpty) {
      _hostels[index] = base;
      notifyListeners();
      return;
    }

    double avg(double Function(ReviewItem r) pick) {
      final sum = all.fold(0.0, (s, r) => s + pick(r));
      return (sum / all.length * 10).round() / 10.0;
    }

    final clean = avg((r) => r.cleanliness.toDouble());
    final food = avg((r) => r.food.toDouble());
    final sec = avg((r) => r.security.toDouble());
    final val = avg((r) => r.value.toDouble());

    _hostels[index] = base.copyWith(
      reviews: all,
      reviewCount: all.length,
      ratingAverage: avg((r) => r.overall),
      ratingBreakdown: [
        RatingCategory(label: 'Cleanliness', score: clean, fraction: clean / 5.0),
        RatingCategory(label: 'Food', score: food, fraction: food / 5.0),
        RatingCategory(label: 'Security', score: sec, fraction: sec / 5.0),
        RatingCategory(label: 'Value', score: val, fraction: val / 5.0),
      ],
    );
    notifyListeners();
  }
}
