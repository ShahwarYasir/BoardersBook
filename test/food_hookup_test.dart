// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:boardersbook/data/food_store.dart';
import 'package:boardersbook/screens/food_detail_screen.dart';
import 'package:boardersbook/screens/food_list_screen.dart';
import 'package:boardersbook/screens/map_screen.dart';
import 'package:boardersbook/theme/app_theme.dart';

Widget app(Widget home, {Key? key}) => MaterialApp(
  key: key,
  theme: AppTheme.lightTheme,
  home: home,
);

void sizePhone(WidgetTester tester, double width) {
  tester.view.physicalSize = Size(width * 2, 844 * 2);
  tester.view.devicePixelRatio = 2;
}

Future<void> submitReview(WidgetTester tester) async {
  for (final category in ['Taste', 'Hygiene', 'Value']) {
    final star = find.bySemanticsLabel('$category, 5 of 5 stars');
    await tester.ensureVisible(star);
    await tester.tap(star);
  }
  await tester.enterText(find.byType(TextField), 'Food was served warm.');
  await tester.tap(find.text('Submit review'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    FoodStore.instance.resetForTesting();
    MapScreen.debugUseNetworkTiles = false;
  });

  tearDown(() => MapScreen.debugUseNetworkTiles = true);

  testWidgets('resolver supplies reviewer identity to food review', (
    tester,
  ) async {
    sizePhone(tester, 390);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    FoodStore.reviewerNameResolver = () => 'Hasana Zahid';
    await tester.pumpWidget(
      app(const FoodDetailScreen(placeId: 'zest_pizza_burger')),
    );
    await tester.tap(find.byKey(const ValueKey('write-food-review-bottom')));
    await tester.pumpAndSettle();
    await submitReview(tester);
    final review = FoodStore.instance
        .placeById('zest_pizza_burger')!
        .reviews
        .first;
    expect(review.reviewerName, 'Hasana Zahid');
    expect(review.initials, 'HZ');
  });

  testWidgets('null resolver uses anonymous reviewer', (tester) async {
    sizePhone(tester, 390);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    FoodStore.reviewerNameResolver = null;
    await tester.pumpWidget(
      app(const FoodDetailScreen(placeId: 'zest_pizza_burger')),
    );
    await tester.tap(find.byKey(const ValueKey('write-food-review-bottom')));
    await tester.pumpAndSettle();
    await submitReview(tester);
    expect(
      FoodStore.instance
          .placeById('zest_pizza_burger')!
          .reviews
          .first
          .reviewerName,
      'Anonymous boarder',
    );
  });

  testWidgets('food map button opens map on phone widths', (tester) async {
    for (final width in [390.0, 320.0]) {
      sizePhone(tester, width);
      await tester.pumpWidget(
        app(
          const Scaffold(body: FoodListScreen()),
          key: ValueKey('food-map-width-$width'),
        ),
      );
      final mapButton = find.byKey(const ValueKey('food-open-map'));
      expect(mapButton, findsOneWidget);
      final buttonRect = tester.getRect(mapButton);
      expect(
        buttonRect.overlaps(Rect.fromLTWH(0, 0, width, 844)),
        isTrue,
      );
      await tester.tap(mapButton);
      await tester.pumpAndSettle();
      expect(find.byType(MapScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }
  });
}
