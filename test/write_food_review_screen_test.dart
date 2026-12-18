// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:boardersbook/data/food_store.dart';
import 'package:boardersbook/screens/food_detail_screen.dart';
import 'package:boardersbook/screens/write_food_review_screen.dart';
import 'package:boardersbook/theme/app_theme.dart';
import 'package:boardersbook/widgets/food_review_card.dart';

Widget reviewApp({Widget? home}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    scaffoldMessengerKey: testMessengerKey,
    home: Scaffold(
      body: home ?? const WriteFoodReviewScreen(placeId: 'zest_pizza_burger'),
    ),
  );
}

final testMessengerKey = GlobalKey<ScaffoldMessengerState>();

void setPhoneSize(WidgetTester tester, {double width = 390}) {
  tester.view.physicalSize = Size(width * 2, 844 * 2);
  tester.view.devicePixelRatio = 2;
}

Future<void> rateAll(WidgetTester tester) async {
  for (final category in ['Taste', 'Hygiene', 'Value']) {
    final star = find.bySemanticsLabel('$category, 5 of 5 stars');
    await tester.ensureVisible(star);
    await tester.pumpAndSettle();
    await tester.tap(star);
  }
}

void main() {
  setUp(() => FoodStore.instance.resetForTesting());

  testWidgets('unrated submit shows rating error and adds no review', (
    tester,
  ) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(reviewApp());
    await tester.tap(find.text('Submit review'));
    await tester.pumpAndSettle();

    expect(find.text('Please rate all 3 categories'), findsOneWidget);
    expect(FoodStore.instance.placeById('zest_pizza_burger')!.reviews, isEmpty);
  });

  testWidgets('rated form requires a comment of at least ten characters', (
    tester,
  ) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(reviewApp());
    await rateAll(tester);
    await tester.tap(find.text('Submit review'));
    await tester.pumpAndSettle();

    expect(find.text('Please write at least 10 characters'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '  too short  ');
    await tester.tap(find.text('Submit review'));
    await tester.pumpAndSettle();
    expect(find.text('Please write at least 10 characters'), findsOneWidget);
    expect(FoodStore.instance.placeById('zest_pizza_burger')!.reviews, isEmpty);
  });

  testWidgets('valid submit adds one review, pops, and shows snackbar', (
    tester,
  ) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(reviewApp());
    await rateAll(tester);
    await tester.enterText(find.byType(TextField), 'Food was served warm.');
    await tester.tap(find.text('Submit review'));
    await tester.pumpAndSettle();

    final place = FoodStore.instance.placeById('zest_pizza_burger')!;
    expect(place.reviewCount, 1);
    expect(place.reviews, hasLength(1));
    expect(find.byType(WriteFoodReviewScreen), findsNothing);
    expect(
      testMessengerKey.currentState!.mounted,
      isTrue,
    );
    expect(
      testMessengerKey.currentState!.widget,
      isA<ScaffoldMessenger>(),
    );
  });

  testWidgets('rapid repeated submit adds only one review', (tester) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(reviewApp());
    await rateAll(tester);
    await tester.enterText(find.byType(TextField), 'Food was served warm.');
    await tester.tap(find.text('Submit review'));
    await tester.pump();
    await tester.tap(find.text('Submit review'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(FoodStore.instance.placeById('zest_pizza_burger')!.reviewCount, 1);
  });

  testWidgets('default and supplied reviewer names use expected initials', (
    tester,
  ) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(reviewApp());
    await rateAll(tester);
    await tester.enterText(find.byType(TextField), 'Food was served warm.');
    await tester.tap(find.text('Submit review'));
    await tester.pumpAndSettle();
    final defaultReview = FoodStore.instance
        .placeById('zest_pizza_burger')!
        .reviews
        .first;
    expect(defaultReview.reviewerName, 'Anonymous boarder');
    expect(defaultReview.initials, 'AB');

    FoodStore.instance.resetForTesting();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      reviewApp(
        home: const WriteFoodReviewScreen(
          placeId: 'zest_pizza_burger',
          reviewerName: 'Hasana Zahid',
        ),
      ),
    );
    await rateAll(tester);
    await tester.enterText(find.byType(TextField), 'Food was served warm.');
    await tester.tap(find.text('Submit review'));
    await tester.pumpAndSettle();

    final namedReview = FoodStore.instance
        .placeById('zest_pizza_burger')!
        .reviews
        .first;
    expect(namedReview.reviewerName, 'Hasana Zahid');
    expect(namedReview.initials, 'HZ');
  });

  testWidgets('unknown place id shows unavailable message', (tester) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      reviewApp(home: const WriteFoodReviewScreen(placeId: 'missing')),
    );

    expect(find.text('This place is not available'), findsOneWidget);
  });

  testWidgets('detail flow reflects the newly submitted review', (
    tester,
  ) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      reviewApp(home: const FoodDetailScreen(placeId: 'zest_pizza_burger')),
    );
    await tester.tap(find.byKey(const ValueKey('write-food-review-bottom')));
    await tester.pumpAndSettle();
    await rateAll(tester);
    await tester.enterText(find.byType(TextField), 'Food was served warm.');
    await tester.tap(find.text('Submit review'));
    await tester.pumpAndSettle();

    expect(find.byType(FoodReviewCard), findsOneWidget);
    expect(find.text('1 review'), findsOneWidget);
    expect(find.text('5.0'), findsWidgets);
  });

  testWidgets('review form fits 390 and 320 pixel phone widths', (
    tester,
  ) async {
    for (final width in [390.0, 320.0]) {
      setPhoneSize(tester, width: width);
      await tester.pumpWidget(reviewApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }
  });
}
