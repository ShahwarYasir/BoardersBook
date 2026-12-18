import 'package:flutter_test/flutter_test.dart';
import 'package:boardersbook/data/food_store.dart';
import 'package:boardersbook/data/mock_food_places.dart';
import 'package:boardersbook/models/food_place.dart';

FoodReviewItem review({
  required String reviewerName,
  required double overall,
  required int taste,
  required int hygiene,
  required int value,
}) {
  return FoodReviewItem(
    reviewerName: reviewerName,
    initials: reviewerName.substring(0, 1),
    relativeDate: 'today',
    overall: overall,
    taste: taste,
    hygiene: hygiene,
    value: value,
    comment: 'Sample review',
  );
}

void main() {
  group('FoodStore', () {
    test('addReview calculates overall average and category breakdown', () {
      final store = FoodStore.instance;
      store.addReview(
        'cedar_tawa',
        review(
          reviewerName: 'Amina',
          overall: 4.3,
          taste: 5,
          hygiene: 4,
          value: 3,
        ),
      );
      store.addReview(
        'cedar_tawa',
        review(
          reviewerName: 'Bilal',
          overall: 3.7,
          taste: 4,
          hygiene: 5,
          value: 4,
        ),
      );

      final place = store.placeById('cedar_tawa')!;
      expect(place.ratingAverage, 4.0);
      expect(place.reviewCount, 2);
      expect(place.ratingBreakdown.map((item) => item.label).toList(), [
        'Taste',
        'Hygiene',
        'Value',
      ]);
      expect(place.ratingBreakdown.map((item) => item.score).toList(), [
        4.5,
        4.5,
        3.5,
      ]);
      expect(place.ratingBreakdown.map((item) => item.fraction).toList(), [
        0.9,
        0.9,
        0.7,
      ]);
    });

    test('newest review is first', () {
      final store = FoodStore.instance;
      store.addReview(
        'orbit_bun',
        review(
          reviewerName: 'Amina',
          overall: 4,
          taste: 4,
          hygiene: 4,
          value: 4,
        ),
      );
      store.addReview(
        'orbit_bun',
        review(
          reviewerName: 'Bilal',
          overall: 5,
          taste: 5,
          hygiene: 5,
          value: 5,
        ),
      );

      expect(
        store.placeById('orbit_bun')!.reviews.map((item) => item.reviewerName),
        ['Bilal', 'Amina'],
      );
    });

    test('unknown place id does nothing', () {
      final store = FoodStore.instance;
      final before = store.places;
      store.addReview(
        'missing_place',
        review(
          reviewerName: 'Amina',
          overall: 4,
          taste: 4,
          hygiene: 4,
          value: 4,
        ),
      );
      expect(store.places, before);
    });

    test('startingPrice is the lowest menu price or null', () {
      expect(
        const FoodPlace(
          id: 'empty',
          name: 'Empty menu',
          category: FoodCategory.cafe,
          description: '',
          area: '',
          latitude: 0,
          longitude: 0,
          priceLevel: PriceLevel.budget,
        ).startingPrice,
        isNull,
      );
      expect(mockFoodPlaces.first.startingPrice, 35);
    });

    test('mock places have unique ids and non-empty menus', () {
      expect(mockFoodPlaces, hasLength(7));
      expect(
        mockFoodPlaces.map((place) => place.id).toSet(),
        hasLength(mockFoodPlaces.length),
      );
      expect(mockFoodPlaces.every((place) => place.menu.isNotEmpty), isTrue);
      expect(
        mockFoodPlaces.every(
          (place) =>
              place.ratingAverage == null &&
              place.reviewCount == 0 &&
              place.reviews.isEmpty,
        ),
        isTrue,
      );
    });
  });
}
