import 'package:flutter/foundation.dart';

import '../models/food_place.dart';
import '../models/hostel.dart';
import 'mock_food_places.dart';

class FoodStore extends ChangeNotifier {
  static final FoodStore instance = FoodStore._();
  static String? Function()? reviewerNameResolver;

  FoodStore._() {
    _places = List<FoodPlace>.from(mockFoodPlaces);
  }

  factory FoodStore() => instance;

  late List<FoodPlace> _places;

  List<FoodPlace> get places => List.unmodifiable(_places);

  @visibleForTesting
  void resetForTesting() {
    reviewerNameResolver = null;
    _places = List<FoodPlace>.from(mockFoodPlaces);
    notifyListeners();
  }

  FoodPlace? placeById(String id) {
    try {
      return _places.firstWhere((place) => place.id == id);
    } catch (_) {
      return null;
    }
  }

  void addReview(String placeId, FoodReviewItem review) {
    // TODO: This stays in memory for now.
    final index = _places.indexWhere((place) => place.id == placeId);
    if (index == -1) return;

    final currentPlace = _places[index];
    final updatedReviews = [review, ...currentPlace.reviews];
    final count = updatedReviews.length;
    final overallSum = updatedReviews.fold<double>(
      0,
      (sum, item) => sum + item.overall,
    );
    final average = (overallSum / count * 10).round() / 10.0;

    double averageFor(int Function(FoodReviewItem) score) {
      final sum = updatedReviews.fold<int>(
        0,
        (total, item) => total + score(item),
      );
      return (sum / count * 10).round() / 10.0;
    }

    final tasteAverage = averageFor((item) => item.taste);
    final hygieneAverage = averageFor((item) => item.hygiene);
    final valueAverage = averageFor((item) => item.value);

    _places[index] = currentPlace.copyWith(
      reviews: updatedReviews,
      reviewCount: count,
      ratingAverage: average,
      ratingBreakdown: [
        RatingCategory(
          label: 'Taste',
          score: tasteAverage,
          fraction: tasteAverage / 5,
        ),
        RatingCategory(
          label: 'Hygiene',
          score: hygieneAverage,
          fraction: hygieneAverage / 5,
        ),
        RatingCategory(
          label: 'Value',
          score: valueAverage,
          fraction: valueAverage / 5,
        ),
      ],
    );
    notifyListeners();
  }
}
