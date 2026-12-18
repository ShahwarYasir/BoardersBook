// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:boardersbook/data/food_store.dart';
import 'package:boardersbook/data/mock_food_places.dart';
import 'package:boardersbook/screens/food_detail_screen.dart';
import 'package:boardersbook/screens/food_list_screen.dart';
import 'package:boardersbook/theme/app_theme.dart';
import 'package:boardersbook/widgets/food_card.dart';

Widget createFoodTestApp() {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: const Scaffold(body: FoodListScreen()),
  );
}

void setPhoneSize(WidgetTester tester, {double width = 390}) {
  tester.view.physicalSize = Size(width * 2, 844 * 2);
  tester.view.devicePixelRatio = 2;
}

void main() {
  setUp(() {
    // These screen tests do not add reviews, so the singleton stays at its mock state.
    FoodStore.instance;
  });

  testWidgets('shows all ten food places in the list', (tester) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(createFoodTestApp());
    final verticalList = find.byType(Scrollable).last;

    for (final place in mockFoodPlaces) {
      final name = find.text(place.name);
      await tester.scrollUntilVisible(name, 220, scrollable: verticalList);
      expect(name, findsOneWidget);
    }
  });

  testWidgets('search narrows places by name, area, and category', (
    tester,
  ) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(createFoodTestApp());
    await tester.enterText(find.byType(TextField), 'bakery');
    await tester.pumpAndSettle();

    expect(find.text('Crusteez'), findsOneWidget);
    expect(find.text('Zest Pizza & Burger'), findsNothing);
  });

  testWidgets('category chip filters places', (tester) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(createFoodTestApp());
    final bakeryChip = find.text('Bakery').first;
    await tester.ensureVisible(bakeryChip);
    await tester.pumpAndSettle();
    await tester.tap(bakeryChip);
    await tester.pumpAndSettle();

    expect(find.text('Crusteez'), findsOneWidget);
    expect(find.text('Zest Pizza & Burger'), findsNothing);
  });

  testWidgets('Budget filter handles listings without prices', (tester) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(createFoodTestApp());
    final budgetChip = find.text('Budget');
    await tester.ensureVisible(budgetChip);
    await tester.pumpAndSettle();
    await tester.tap(budgetChip);
    await tester.pumpAndSettle();

    final firstFoodCard = tester.widget<FoodCard>(find.byType(FoodCard).first);
    expect(firstFoodCard.place.startingPrice, 100);
    expect(
      mockFoodPlaces
          .where((place) => place.startingPrice == null)
          .map((place) => place.id),
      ['makhan_malai_restaurant', 'hujra_restaurant', 'the_smoke_cafe'],
    );
    expect(find.textContaining('From Rs 100'), findsWidgets);
  });

  testWidgets('shows the no-results message', (tester) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(createFoodTestApp());
    await tester.enterText(find.byType(TextField), 'no matching place');
    await tester.pumpAndSettle();

    expect(find.text('No food places found'), findsOneWidget);
  });

  testWidgets('tapping a food card opens its detail placeholder', (
    tester,
  ) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(createFoodTestApp());
    await tester.tap(find.byKey(const ValueKey('food-card-zest_pizza_burger')));
    await tester.pumpAndSettle();

    expect(find.byType(FoodDetailScreen), findsOneWidget);
    expect(find.text('Zest Pizza & Burger'), findsOneWidget);
  });

  testWidgets('layout fits 390 and 320 pixel phone widths', (tester) async {
    for (final width in [390.0, 320.0]) {
      setPhoneSize(tester, width: width);
      await tester.pumpWidget(createFoodTestApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }
  });
}
