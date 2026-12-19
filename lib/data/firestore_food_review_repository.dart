import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/food_place.dart';
import '../services/auth_service.dart';
import 'food_review_repository.dart';

const String foodReviewCollectionName = 'food_places';

class FirestoreFoodReviewRepository implements FoodReviewRepository {
  FirestoreFoodReviewRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _reviews(String placeId) {
    return _firestore
        .collection(foodReviewCollectionName)
        .doc(placeId)
        .collection('reviews');
  }

  @override
  Stream<List<FoodReviewItem>> watchReviews(String placeId) {
    return _reviews(placeId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((document) => _fromDocument(document.data()))
              .toList(growable: false),
        )
        .handleError((Object error, StackTrace stackTrace) {
          debugPrint('Food review listener error ($placeId): $error');
        });
  }

  FoodReviewItem _fromDocument(Map<String, dynamic> data) {
    final createdAt = data['createdAt'];
    final overall = data['overall'];
    final taste = data['taste'];
    final hygiene = data['hygiene'];
    final value = data['value'];

    return FoodReviewItem(
      reviewerName: data['reviewerName'] is String
          ? data['reviewerName'] as String
          : 'Anonymous boarder',
      initials: data['initials'] is String ? data['initials'] as String : 'AB',
      relativeDate: createdAt is Timestamp
          ? _relativeDate(createdAt.toDate())
          : 'Just now',
      overall: overall is num ? overall.toDouble() : 0,
      taste: taste is num ? taste.toInt() : 0,
      hygiene: hygiene is num ? hygiene.toInt() : 0,
      value: value is num ? value.toInt() : 0,
      comment: data['comment'] is String ? data['comment'] as String : '',
    );
  }

  String _relativeDate(DateTime date) {
    final difference = DateTime.now().difference(date);
    if (difference.isNegative || difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes} min ago';
    if (difference.inHours < 24) return '${difference.inHours} hr ago';
    if (difference.inDays < 30) {
      final days = difference.inDays;
      return '$days ${days == 1 ? 'day' : 'days'} ago';
    }
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Future<void> saveReview(String placeId, FoodReviewItem review) async {
    final user = AuthService.instance.currentUser;
    if (user == null) throw 'Please log in to write a review.';

    final comment = review.comment.trim();
    if (comment.length < 10) {
      throw 'Please write at least 10 characters';
    }
    if (comment.length > 1000) {
      throw 'Please keep your review to 1000 characters or fewer';
    }
    if (!review.overall.isFinite || review.overall < 1 || review.overall > 5) {
      throw 'Please provide an overall rating from 1 to 5';
    }
    if ([
      review.taste,
      review.hygiene,
      review.value,
    ].any((rating) => rating < 1 || rating > 5)) {
      throw 'Please rate each category from 1 to 5';
    }

    await _reviews(placeId).doc(user.uid).set({
      'uid': user.uid,
      'comment': comment,
      'overall': review.overall,
      'reviewerName': review.reviewerName,
      'initials': review.initials,
      'taste': review.taste,
      'hygiene': review.hygiene,
      'value': review.value,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
