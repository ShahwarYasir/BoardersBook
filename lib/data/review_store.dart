import 'package:flutter/foundation.dart';
import '../models/hostel.dart';
import 'mock_hostels.dart';

class ReviewStore extends ChangeNotifier {
  static final ReviewStore instance = ReviewStore._();

  ReviewStore._() {
    _hostels = List<Hostel>.from(mockHostels);
  }

  factory ReviewStore() => instance;

  late List<Hostel> _hostels;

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

  void addReview(String hostelId, ReviewItem review) {
    // TODO: In production, save review to Firestore under /hostels/{hostelId}/reviews
    // and use the logged-in Firebase user for reviewer identity.
    final index = _hostels.indexWhere((h) => h.id == hostelId);
    if (index == -1) return;

    final currentHostel = _hostels[index];
    // Newest reviews first
    final updatedReviews = [review, ...currentHostel.reviews];
    final count = updatedReviews.length;

    // Recalculate ratingAverage (mean of all reviews' overall scores, rounded to one decimal)
    final double overallSum =
        updatedReviews.fold(0.0, (sum, r) => sum + r.overall);
    final double average = (overallSum / count * 10).round() / 10.0;

    // Recalculate ratingBreakdown (average of each category over all reviews, with bar fill as average / 5)
    final double cleanlinessSum =
        updatedReviews.fold(0.0, (sum, r) => sum + r.cleanliness);
    final double foodSum = updatedReviews.fold(0.0, (sum, r) => sum + r.food);
    final double securitySum =
        updatedReviews.fold(0.0, (sum, r) => sum + r.security);
    final double valueSum =
        updatedReviews.fold(0.0, (sum, r) => sum + r.value);

    final double cleanAvg = (cleanlinessSum / count * 10).round() / 10.0;
    final double foodAvg = (foodSum / count * 10).round() / 10.0;
    final double secAvg = (securitySum / count * 10).round() / 10.0;
    final double valAvg = (valueSum / count * 10).round() / 10.0;

    final updatedBreakdown = [
      RatingCategory(
        label: 'Cleanliness',
        score: cleanAvg,
        fraction: cleanAvg / 5.0,
      ),
      RatingCategory(
        label: 'Food',
        score: foodAvg,
        fraction: foodAvg / 5.0,
      ),
      RatingCategory(
        label: 'Security',
        score: secAvg,
        fraction: secAvg / 5.0,
      ),
      RatingCategory(
        label: 'Value',
        score: valAvg,
        fraction: valAvg / 5.0,
      ),
    ];

    _hostels[index] = currentHostel.copyWith(
      reviews: updatedReviews,
      reviewCount: count,
      ratingAverage: average,
      ratingBreakdown: updatedBreakdown,
    );

    notifyListeners();
  }
}
