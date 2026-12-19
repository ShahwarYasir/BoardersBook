// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:boardersbook/data/food_store.dart';
import 'package:boardersbook/data/mock_food_places.dart';
import 'package:boardersbook/models/food_place.dart';
import 'package:boardersbook/screens/food_detail_screen.dart';
import 'package:boardersbook/screens/food_list_screen.dart';
import 'package:boardersbook/theme/app_theme.dart';
import 'package:boardersbook/widgets/food_card.dart';

void _emptyTap() {}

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

  testWidgets('shows all four food places in the list', (tester) async {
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

  testWidgets('Budget filter puts the lowest sample price first', (
    tester,
  ) async {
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
    expect(find.textContaining('From Rs 100'), findsWidgets);
  });

  testWidgets(
    'category chips include only categories in use and fixed filters',
    (tester) async {
      setPhoneSize(tester);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createFoodTestApp());

      for (final category in [
        'All',
        'Fast food',
        'Bakery',
        'Budget',
        'Top rated',
      ]) {
        expect(find.byKey(ValueKey('food-filter-$category')), findsOneWidget);
      }
      for (final category in ['Desi', 'Cafe', 'Chinese']) {
        expect(find.byKey(ValueKey('food-filter-$category')), findsNothing);
      }
    },
  );

  testWidgets('card with a locally defined place without a price omits it', (
    tester,
  ) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const placeWithoutPrice = FoodPlace(
      id: 'no_price',
      name: 'Place without a price',
      category: FoodCategory.fastFood,
      description: '',
      area: 'Park Road',
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          body: FoodCard(place: placeWithoutPrice, onTap: _emptyTap),
        ),
      ),
    );

    expect(placeWithoutPrice.startingPrice, isNull);
    expect(find.textContaining('From Rs'), findsNothing);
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

  testWidgets('tapping a food card opens its detail screen', (tester) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(createFoodTestApp());
    await tester.tap(find.byKey(const ValueKey('food-card-zest_pizza_burger')));
    await tester.pumpAndSettle();

    expect(find.byType(FoodDetailScreen), findsOneWidget);
    expect(find.text('Zest Pizza & Burger'), findsOneWidget);
  });

  testWidgets('sample food card price is labeled as sample', (tester) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          body: FoodCard(
            place: FoodPlace(
              id: 'sample_price',
              name: 'Sample price place',
              category: FoodCategory.fastFood,
              description: '',
              area: 'Park Road',
              isSampleData: true,
              menu: [FoodMenuItem(name: 'Item', price: 321)],
            ),
            onTap: _emptyTap,
          ),
        ),
      ),
    );

    expect(find.text('From Rs 321 (sample)'), findsOneWidget);
  });

  testWidgets('non-sample food card price has no sample label', (tester) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          body: FoodCard(
            place: FoodPlace(
              id: 'verified_price',
              name: 'Verified price place',
              category: FoodCategory.fastFood,
              description: '',
              area: 'Park Road',
              menu: [FoodMenuItem(name: 'Item', price: 321)],
            ),
            onTap: _emptyTap,
          ),
        ),
      ),
    );

    expect(find.text('From Rs 321'), findsOneWidget);
    expect(find.textContaining('(sample)'), findsNothing);
  });

  testWidgets('sample Fast food categories stay visible in the filter', (
    tester,
  ) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(createFoodTestApp());
    final fastFoodChip = find.text('Fast food').first;
    await tester.tap(fastFoodChip);
    await tester.pumpAndSettle();
    final list = find.byType(Scrollable).last;

    for (final id in ['beefry', 'gb_trios']) {
      final card = find.byKey(ValueKey('food-card-$id'));
      await tester.scrollUntilVisible(card, 220, scrollable: list);
      expect(
        find.descendant(of: card, matching: find.text('Fast food (sample)')),
        findsOneWidget,
      );
    }
  });

  testWidgets('Fast food sample categories are labeled in food details', (
    tester,
  ) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final id in ['beefry', 'gb_trios']) {
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(id),
          theme: AppTheme.lightTheme,
          home: FoodDetailScreen(placeId: id),
        ),
      );
      expect(find.text('Fast food (sample)'), findsOneWidget);
    }
    await tester.pumpWidget(createFoodTestApp());
    final crusteezCard = find.byKey(const ValueKey('food-card-crusteez'));
    await tester.scrollUntilVisible(
      crusteezCard,
      220,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(crusteezCard);
    await tester.pumpAndSettle();
    expect(find.text('Bakery'), findsOneWidget);
    expect(find.text('Bakery (sample)'), findsNothing);
  });

  testWidgets('FoodCard accessibility label marks sample category and price', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FoodCard(
            place: mockFoodPlaces.firstWhere((place) => place.id == 'beefry'),
            onTap: _emptyTap,
          ),
        ),
      ),
    );

    expect(
      find.bySemanticsLabel(
        RegExp(r'Fast food \(sample\).*From Rs 100 \(sample\)'),
      ),
      findsOneWidget,
    );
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
