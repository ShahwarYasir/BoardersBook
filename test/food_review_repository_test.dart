// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:boardersbook/data/food_review_repository.dart';
import 'package:boardersbook/data/food_store.dart';
import 'package:boardersbook/data/firestore_food_review_repository.dart';
import 'package:boardersbook/models/food_place.dart';
import 'package:boardersbook/screens/food_detail_screen.dart';
import 'package:boardersbook/screens/write_food_review_screen.dart';
import 'package:boardersbook/theme/app_theme.dart';
import 'package:boardersbook/widgets/food_review_card.dart';

class _FakeFoodReviewRepository implements FoodReviewRepository {
  final Map<String, StreamController<List<FoodReviewItem>>> _controllers = {};
  final Map<String, List<FoodReviewItem>> _reviews = {};
  final List<(String, FoodReviewItem)> savedReviews = [];
  Object? saveError;

  StreamController<List<FoodReviewItem>> _controllerFor(String placeId) {
    return _controllers.putIfAbsent(
      placeId,
      () => StreamController<List<FoodReviewItem>>.broadcast(sync: true),
    );
  }

  @override
  Stream<List<FoodReviewItem>> watchReviews(String placeId) {
    return _controllerFor(placeId).stream;
  }

  @override
  Future<void> saveReview(String placeId, FoodReviewItem review) async {
    final error = saveError;
    if (error != null) throw error;
    savedReviews.add((placeId, review));
    final updated = <FoodReviewItem>[
      review,
      ...(_reviews[placeId] ?? const <FoodReviewItem>[]),
    ];
    _reviews[placeId] = updated;
    _controllerFor(placeId).add(List.unmodifiable(updated));
  }

  void emit(String placeId, List<FoodReviewItem> reviews) {
    _reviews[placeId] = List.of(reviews);
    _controllerFor(placeId).add(List.unmodifiable(reviews));
  }

  Future<void> close() async {
    for (final controller in _controllers.values) {
      await controller.close();
    }
  }
}

class _FakeRepositoryFailure implements Exception {
  final String code;
  final String message;

  const _FakeRepositoryFailure(this.code, this.message);

  @override
  String toString() => '$code: $message';
}

FoodReviewItem _review({
  required String name,
  required double overall,
  required int rating,
  String comment = 'Food was good.',
}) {
  return FoodReviewItem(
    reviewerName: name,
    initials: name
        .split(RegExp(r'\s+'))
        .take(2)
        .map((word) => word[0].toUpperCase())
        .join(),
    relativeDate: 'Just now',
    overall: overall,
    taste: rating,
    hygiene: rating,
    value: rating,
    comment: comment,
  );
}

Widget _app({GlobalKey<ScaffoldMessengerState>? messengerKey}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    scaffoldMessengerKey: messengerKey,
    home: const FoodDetailScreen(placeId: 'zest_pizza_burger'),
  );
}

void _setPhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2;
}

Future<void> _openReview(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('write-food-review-bottom')));
  await tester.pumpAndSettle();
}

Future<void> _disposeRepository(_FakeFoodReviewRepository repository) async {
  FoodStore.instance.resetForTesting();
  await repository.close();
}

Future<void> _rateAll(WidgetTester tester) async {
  for (final category in ['Taste', 'Hygiene', 'Value']) {
    final star = find.bySemanticsLabel('$category, 5 of 5 stars');
    await tester.ensureVisible(star);
    await tester.pumpAndSettle();
    await tester.tap(star);
  }
}

void main() {
  setUp(() => FoodStore.instance.resetForTesting());

  test('Firestore reviews use the requested collection path', () {
    expect(foodReviewCollectionName, 'food_places');
  });

  testWidgets('stream reviews show both accounts and their average', (
    tester,
  ) async {
    _setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _FakeFoodReviewRepository();
    addTearDown(() => _disposeRepository(repository));
    FoodStore.instance.useRepository(repository);

    await tester.pumpWidget(_app());
    repository.emit('zest_pizza_burger', [
      _review(name: 'Amina Ali', overall: 4, rating: 4),
      _review(name: 'Bilal Khan', overall: 5, rating: 5),
    ]);
    await tester.pump();
    await tester.scrollUntilVisible(
      find.byType(FoodReviewCard).first,
      220,
      scrollable: find.byType(Scrollable).first,
    );

    final place = FoodStore.instance.placeById('zest_pizza_burger')!;
    expect(place.reviewCount, 2);
    expect(place.ratingAverage, 4.5);
    expect(find.text('Amina Ali'), findsOneWidget);
    expect(find.text('Bilal Khan'), findsOneWidget);
    expect(find.text('2 reviews'), findsOneWidget);
    expect(find.text('4.5'), findsWidgets);
  });

  testWidgets('successful submit saves once and returns to the detail screen', (
    tester,
  ) async {
    _setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final messengerKey = GlobalKey<ScaffoldMessengerState>();
    final repository = _FakeFoodReviewRepository();
    addTearDown(() => _disposeRepository(repository));
    FoodStore.instance.useRepository(repository);

    await tester.pumpWidget(_app(messengerKey: messengerKey));
    await _openReview(tester);
    await _rateAll(tester);
    await tester.enterText(find.byType(TextField), 'Good food!');
    await tester.tap(find.text('Submit review'));
    await tester.pumpAndSettle();

    expect(repository.savedReviews, hasLength(1));
    expect(repository.savedReviews.single.$1, 'zest_pizza_burger');
    expect(find.byType(WriteFoodReviewScreen), findsNothing);
    expect(find.text('Thanks, your review has been added.'), findsOneWidget);
  });

  testWidgets('permission denied keeps the review form and typed comment', (
    tester,
  ) async {
    _setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _FakeFoodReviewRepository()
      ..saveError = const _FakeRepositoryFailure(
        'permission-denied',
        'not authorized',
      );
    addTearDown(() => _disposeRepository(repository));
    FoodStore.instance.useRepository(repository);

    await tester.pumpWidget(_app());
    await _openReview(tester);
    await _rateAll(tester);
    await tester.enterText(find.byType(TextField), 'Good food!');
    await tester.tap(find.text('Submit review'));
    await tester.pumpAndSettle();

    expect(
      find.text('Could not save your review. Please try again later.'),
      findsOneWidget,
    );
    expect(find.byType(WriteFoodReviewScreen), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Good food!',
    );
    expect(repository.savedReviews, isEmpty);
  });

  testWidgets('comment length accepts 10 and 1000, rejects 9 and 1001', (
    tester,
  ) async {
    _setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final length in [9, 10, 1000, 1001]) {
      await tester.pumpWidget(const SizedBox.shrink());
      FoodStore.instance.resetForTesting();
      final repository = _FakeFoodReviewRepository();
      FoodStore.instance.useRepository(repository);

      await tester.pumpWidget(_app());
      await _openReview(tester);
      await _rateAll(tester);
      await tester.enterText(find.byType(TextField), 'x' * length);
      await tester.tap(find.text('Submit review'));
      await tester.pumpAndSettle();

      if (length == 9 || length == 1001) {
        expect(repository.savedReviews, isEmpty);
        expect(find.byType(WriteFoodReviewScreen), findsOneWidget);
        expect(
          find.text(
            length == 9
                ? 'Please write at least 10 characters'
                : 'Please keep your review to 1000 characters or fewer',
          ),
          findsOneWidget,
        );
      } else {
        expect(repository.savedReviews, hasLength(1));
        expect(find.byType(WriteFoodReviewScreen), findsNothing);
      }
      await _disposeRepository(repository);
    }
  });

  test('default in-memory repository adds reviews newest first', () async {
    final store = FoodStore.instance;
    await store.addReview(
      'crusteez',
      _review(name: 'Amina', overall: 4, rating: 4),
    );
    await store.addReview(
      'crusteez',
      _review(name: 'Bilal', overall: 5, rating: 5),
    );

    final place = store.placeById('crusteez')!;
    expect(place.reviews.map((review) => review.reviewerName), [
      'Bilal',
      'Amina',
    ]);
    expect(place.reviewCount, 2);
    expect(place.ratingAverage, 4.5);
  });

  test(
    'resetForTesting cancels the old stream and restores memory storage',
    () async {
      final store = FoodStore.instance;
      final repository = _FakeFoodReviewRepository();
      store.useRepository(repository);
      repository.emit('zest_pizza_burger', [
        _review(name: 'Amina', overall: 4, rating: 4),
      ]);
      expect(store.placeById('zest_pizza_burger')!.reviewCount, 1);

      store.resetForTesting();
      repository.emit('zest_pizza_burger', [
        _review(name: 'Bilal', overall: 5, rating: 5),
      ]);
      expect(store.placeById('zest_pizza_burger')!.reviewCount, 0);

      await store.addReview(
        'zest_pizza_burger',
        _review(name: 'Amina', overall: 4, rating: 4),
      );
      expect(store.placeById('zest_pizza_burger')!.reviewCount, 1);
      await _disposeRepository(repository);
    },
  );
}
