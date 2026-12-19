import 'dart:async';

import '../models/food_place.dart';

abstract class FoodReviewRepository {
  Stream<List<FoodReviewItem>> watchReviews(String placeId);

  Future<void> saveReview(String placeId, FoodReviewItem review);
}

/// In-memory implementation used by previews and tests.
class InMemoryFoodReviewRepository implements FoodReviewRepository {
  final Map<String, List<FoodReviewItem>> _reviews = {};
  final Map<String, StreamController<List<FoodReviewItem>>> _controllers = {};

  StreamController<List<FoodReviewItem>> _controllerFor(String placeId) {
    return _controllers.putIfAbsent(
      placeId,
      () => StreamController<List<FoodReviewItem>>.broadcast(
        sync: true,
        onListen: () {
          final controller = _controllers[placeId];
          if (controller != null && !controller.isClosed) {
            controller.add(
              List<FoodReviewItem>.unmodifiable(
                _reviews[placeId] ?? const <FoodReviewItem>[],
              ),
            );
          }
        },
      ),
    );
  }

  @override
  Stream<List<FoodReviewItem>> watchReviews(String placeId) {
    return _controllerFor(placeId).stream;
  }

  @override
  Future<void> saveReview(String placeId, FoodReviewItem review) {
    final updated = List<FoodReviewItem>.of(_reviews[placeId] ?? const []);
    updated.insert(0, review);
    _reviews[placeId] = updated;
    _controllerFor(placeId).add(List<FoodReviewItem>.unmodifiable(updated));
    return Future<void>.value();
  }
}
