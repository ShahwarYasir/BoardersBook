import 'package:flutter_test/flutter_test.dart';
import 'package:boardersbook/data/food_store.dart';
import 'package:boardersbook/data/map_locations.dart';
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
      expect(mockFoodPlaces.first.startingPrice, 100);
    });

    test('mock list contains exactly the four photo places', () {
      expect(mockFoodPlaces.map((place) => place.id).toSet(), {
        'zest_pizza_burger',
        'crusteez',
        'beefry',
        'gb_trios',
      });
      expect(mockFoodPlaces, hasLength(4));
      expect(
        mockFoodPlaces.map((place) => place.id).toSet(),
        hasLength(mockFoodPlaces.length),
      );
      expect(mockFoodPlaces.every((place) => place.priceLevel == null), isTrue);
      expect(
        mockFoodPlaces
            .where((place) => place.menu.isNotEmpty)
            .every((place) => place.isSampleData),
        isTrue,
      );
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

    test(
      'photo places have locations and null coordinates stay unsupported',
      () {
        expect(
          mockFoodPlaces
              .where((place) => place.hasLocation)
              .map((place) => place.id),
          ['zest_pizza_burger', 'crusteez', 'beefry', 'gb_trios'],
        );
        expect(mockFoodPlaces.first.hasLocation, isTrue);
        expect(
          const FoodPlace(
            id: 'no_location',
            name: 'Place without a location',
            category: FoodCategory.cafe,
            description: '',
            area: '',
          ).hasLocation,
          isFalse,
        );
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
      },
    );

    test('copyWith preserves and changes sample-data status', () {
      final zest = mockFoodPlaces.first;
      expect(zest.copyWith().isSampleData, isTrue);
      expect(zest.copyWith(isSampleData: false).isSampleData, isFalse);

      final beefry = mockFoodPlaces.firstWhere((place) => place.id == 'beefry');
      final gbTrios = mockFoodPlaces.firstWhere(
        (place) => place.id == 'gb_trios',
      );
      expect(beefry.categoryIsSample, isTrue);
      expect(gbTrios.categoryIsSample, isTrue);
      expect(
        mockFoodPlaces
            .where((place) => place.categoryIsSample)
            .map((place) => place.id),
        ['beefry', 'gb_trios'],
      );
      expect(beefry.copyWith().categoryIsSample, isTrue);
      expect(
        beefry.copyWith(categoryIsSample: false).categoryIsSample,
        isFalse,
      );
    });

    test('sample food and hostel coordinates stay near Hostel City', () {
      const centerLatitude = 33.6578;
      const centerLongitude = 73.1589;
      expect(mockFoodPlaces.first.latitude, 33.657826);
      expect(mockFoodPlaces.first.longitude, 73.158922);
      expect(
        hostelMapLocations.keys,
        containsAll([
          'premium_hostels',
          'bread_and_bed',
          'palmetto_heights',
          'white_palace',
        ]),
      );
      final sampleCoordinates = [
        for (final place in mockFoodPlaces)
          if (place.isSampleData && place.hasLocation)
            (place.latitude!, place.longitude!),
        for (final location in hostelMapLocations.values)
          (location.latitude!, location.longitude!),
      ];

      expect(kHostelLocationsAreSamples, isTrue);
      expect(
        sampleCoordinates.every(
          (point) =>
              (point.$1 - centerLatitude).abs() <= 0.01 &&
              (point.$2 - centerLongitude).abs() <= 0.01,
        ),
        isTrue,
      );
    });
  });
}
