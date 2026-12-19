// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:boardersbook/data/food_store.dart';
import 'package:boardersbook/models/food_place.dart';
import 'package:boardersbook/screens/food_detail_screen.dart';
import 'package:boardersbook/screens/write_food_review_screen.dart';
import 'package:boardersbook/theme/app_theme.dart';
import 'package:boardersbook/widgets/food_empty_reviews_card.dart';
import 'package:boardersbook/widgets/food_review_card.dart';
import 'package:boardersbook/widgets/rating_stars.dart';

Widget createFoodDetailApp({
  String placeId = 'zest_pizza_burger',
  FoodPlace? placeOverride,
}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: FoodDetailScreen(placeId: placeId, placeOverride: placeOverride),
  );
}

void setPhoneSize(WidgetTester tester, {double width = 390}) {
  tester.view.physicalSize = Size(width * 2, 844 * 2);
  tester.view.devicePixelRatio = 2;
}

void main() {
  setUp(() {
    FoodStore.instance.resetForTesting();
  });

  testWidgets('place without a menu shows no sample-menu note', (tester) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const placeWithoutMenu = FoodPlace(
      id: 'no_menu',
      name: 'Place without a menu',
      category: FoodCategory.cafe,
      description: '',
      area: 'Park Road',
    );
    await tester.pumpWidget(
      createFoodDetailApp(
        placeId: placeWithoutMenu.id,
        placeOverride: placeWithoutMenu,
      ),
    );
    await tester.scrollUntilVisible(
      find.text('Menu not added yet'),
      250,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Menu not added yet'), findsOneWidget);
    expect(find.text('Sample menu. Prices are not verified.'), findsNothing);
  });

  testWidgets('sample menu shows the unverified price note', (tester) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(createFoodDetailApp());
    await tester.scrollUntilVisible(
      find.text('Sample menu. Prices are not verified.'),
      250,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Sample menu. Prices are not verified.'), findsOneWidget);
  });

  testWidgets('local place with null location, price and hours still renders', (
    tester,
  ) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const localPlace = FoodPlace(
      id: 'local_missing_data',
      name: 'Local place',
      category: FoodCategory.cafe,
      description: '',
      area: 'Park Road',
    );
    await tester.pumpWidget(
      createFoodDetailApp(placeId: localPlace.id, placeOverride: localPlace),
    );

    expect(find.text('Local place'), findsOneWidget);
    expect(find.text('Hours not listed'), findsOneWidget);
    expect(localPlace.hasLocation, isFalse);
    expect(localPlace.startingPrice, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no-review state shows food empty card without a rating', (
    tester,
  ) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(createFoodDetailApp());

    expect(find.byType(FoodEmptyReviewsCard), findsOneWidget);
    expect(find.byType(RatingStars), findsNothing);
    expect(find.text('Ratings'), findsNothing);
  });

  testWidgets('new review updates the detail screen and rating summary', (
    tester,
  ) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(createFoodDetailApp());
    FoodStore.instance.addReview(
      'zest_pizza_burger',
      const FoodReviewItem(
        reviewerName: 'Amina',
        initials: 'A',
        relativeDate: 'today',
        overall: 4.5,
        taste: 5,
        hygiene: 4,
        value: 4,
        comment: 'Sample food review',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(FoodReviewCard), findsOneWidget);
    expect(find.text('1 review'), findsOneWidget);
    expect(find.text('4.5'), findsWidgets);
    expect(find.text('Sample food review'), findsOneWidget);
  });

  testWidgets('unknown place id shows an unavailable message', (tester) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(createFoodDetailApp(placeId: 'missing_place'));

    expect(find.text('This place is not available'), findsOneWidget);
  });

  testWidgets('Write a review opens the food review form', (tester) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(createFoodDetailApp());
    await tester.tap(find.byKey(const ValueKey('write-food-review-bottom')));
    await tester.pumpAndSettle();

    expect(find.byType(WriteFoodReviewScreen), findsOneWidget);
    expect(find.text('Reviewing Zest Pizza & Burger'), findsOneWidget);
  });

  testWidgets('detail layout fits 390 and 320 pixel phone widths', (
    tester,
  ) async {
    for (final width in [390.0, 320.0]) {
      setPhoneSize(tester, width: width);
      await tester.pumpWidget(createFoodDetailApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }
  });
}
