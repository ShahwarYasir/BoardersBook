// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:boardersbook/data/food_store.dart';
import 'package:boardersbook/models/food_place.dart';
import 'package:boardersbook/screens/food_detail_screen.dart';
import 'package:boardersbook/screens/write_food_review_screen.dart';
import 'package:boardersbook/theme/app_theme.dart';
import 'package:boardersbook/widgets/empty_reviews_card.dart';
import 'package:boardersbook/widgets/food_review_card.dart';
import 'package:boardersbook/widgets/rating_stars.dart';

Widget createFoodDetailApp({String placeId = 'cedar_tawa'}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: FoodDetailScreen(placeId: placeId),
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

  testWidgets('menu items, notes, and prices render', (tester) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(createFoodDetailApp());
    final menuItem = find.text('Chicken karahi');
    await tester.scrollUntilVisible(
      menuItem,
      250,
      scrollable: find.byType(Scrollable).first,
    );

    expect(menuItem, findsOneWidget);
    expect(find.text('Half'), findsOneWidget);
    expect(find.text('Rs 1,250'), findsOneWidget);
  });

  testWidgets('no-review state shows EmptyReviewsCard without a rating', (
    tester,
  ) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(createFoodDetailApp());

    expect(find.byType(EmptyReviewsCard), findsOneWidget);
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
      'cedar_tawa',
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

  testWidgets('Write a review opens the Phase 4 placeholder', (tester) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(createFoodDetailApp());
    await tester.tap(find.byKey(const ValueKey('write-food-review-bottom')));
    await tester.pumpAndSettle();

    expect(find.byType(WriteFoodReviewScreen), findsOneWidget);
    expect(find.text('Cedar Tawa Kitchen'), findsOneWidget);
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
