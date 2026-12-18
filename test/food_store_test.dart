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
    setUp(() => FoodStore.instance.resetForTesting());

    test('addReview calculates overall average and category breakdown', () {
      final store = FoodStore.instance;
      store.addReview(
        'zest_pizza_burger',
        review(
          reviewerName: 'Amina',
          overall: 4.3,
          taste: 5,
          hygiene: 4,
          value: 3,
        ),
      );
      store.addReview(
        'zest_pizza_burger',
        review(
          reviewerName: 'Bilal',
          overall: 3.7,
          taste: 4,
          hygiene: 5,
          value: 4,
        ),
      );

      final place = store.placeById('zest_pizza_burger')!;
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
        'crusteez',
        review(
          reviewerName: 'Amina',
          overall: 4,
          taste: 4,
          hygiene: 4,
          value: 4,
        ),
      );
      store.addReview(
        'crusteez',
        review(
          reviewerName: 'Bilal',
          overall: 5,
          taste: 5,
          hygiene: 5,
          value: 5,
        ),
      );

      expect(
        store.placeById('crusteez')!.reviews.map((item) => item.reviewerName),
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
          latitude: null,
          longitude: null,
        ).startingPrice,
        isNull,
      );
      expect(mockFoodPlaces.first.startingPrice, isNull);
    });

    test('places have unique ids and menus remain empty when unknown', () {
      expect(mockFoodPlaces, hasLength(8));
      expect(
        mockFoodPlaces.map((place) => place.id).toSet(),
        hasLength(mockFoodPlaces.length),
      );
      expect(mockFoodPlaces.every((place) => place.menu.isEmpty), isTrue);
      expect(mockFoodPlaces.every((place) => place.priceLevel == null), isTrue);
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

    test('hasLocation is true only when both coordinates are supplied', () {
      expect(
        mockFoodPlaces
            .where((place) => place.hasLocation)
            .map((place) => place.id),
        ['zest_pizza_burger'],
      );
      expect(mockFoodPlaces.first.hasLocation, isTrue);
      expect(mockFoodPlaces[1].hasLocation, isFalse);
      expect(
        const FoodPlace(
          id: 'partial_location',
          name: 'Place',
          category: FoodCategory.cafe,
          description: '',
          area: '',
          latitude: 1,
        ).hasLocation,
        isFalse,
      );
    });
  });
}
