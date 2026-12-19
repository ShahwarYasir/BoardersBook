import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/food_place.dart';
import '../models/hostel.dart';
import 'food_review_repository.dart';
import 'mock_food_places.dart';

class FoodStore extends ChangeNotifier {
  static final FoodStore instance = FoodStore._();
  static String? Function()? reviewerNameResolver;

  FoodStore._() {
    _places = List<FoodPlace>.from(mockFoodPlaces);
    _basePlaces = {for (final place in mockFoodPlaces) place.id: place};
    _repository = InMemoryFoodReviewRepository();
    _subscribeToRepository();
  }

  factory FoodStore() => instance;

  late List<FoodPlace> _places;
  late Map<String, FoodPlace> _basePlaces;
  late FoodReviewRepository _repository;
  final Map<String, List<FoodReviewItem>> _reviewsByPlace = {};
  final Map<String, StreamSubscription<List<FoodReviewItem>>> _subscriptions =
      {};
  int _repositoryGeneration = 0;

  List<FoodPlace> get places => List.unmodifiable(_places);

  void useRepository(FoodReviewRepository repository) {
    _cancelSubscriptions();
    _repositoryGeneration++;
    _repository = repository;
    _reviewsByPlace.clear();
    _places = List<FoodPlace>.from(_basePlaces.values);
    _subscribeToRepository();
    notifyListeners();
  }

  void _subscribeToRepository() {
    final generation = _repositoryGeneration;
    for (final placeId in _basePlaces.keys) {
      final subscription = _repository
          .watchReviews(placeId)
          .listen(
            (reviews) {
              if (generation != _repositoryGeneration) return;
              _reviewsByPlace[placeId] = List<FoodReviewItem>.unmodifiable(
                reviews,
              );
              _rebuildPlace(placeId);
            },
            onError: (Object error, StackTrace stackTrace) {
              debugPrint('Food review stream error ($placeId): $error');
            },
          );
      _subscriptions[placeId] = subscription;
    }
  }

  void _cancelSubscriptions() {
    for (final subscription in _subscriptions.values) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
  }

  @visibleForTesting
  void resetForTesting() {
    reviewerNameResolver = null;
    _cancelSubscriptions();
    _repositoryGeneration++;
    _repository = InMemoryFoodReviewRepository();
    _reviewsByPlace.clear();
    _places = List<FoodPlace>.from(_basePlaces.values);
    _subscribeToRepository();
    notifyListeners();
  }

  FoodPlace? placeById(String id) {
    try {
      return _places.firstWhere((place) => place.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> addReview(String placeId, FoodReviewItem review) {
    if (!_basePlaces.containsKey(placeId)) return Future<void>.value();
    return _repository.saveReview(placeId, review);
  }

  void _rebuildPlace(String placeId) {
    final basePlace = _basePlaces[placeId];
    final index = _places.indexWhere((place) => place.id == placeId);
    if (basePlace == null || index == -1) return;

    final updatedReviews = _reviewsByPlace[placeId] ?? const [];
    if (updatedReviews.isEmpty) {
      _places[index] = basePlace.copyWith(
        reviews: const [],
        reviewCount: 0,
        ratingBreakdown: const [],
      );
      notifyListeners();
      return;
    }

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

    _places[index] = basePlace.copyWith(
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
