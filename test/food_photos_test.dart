// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:boardersbook/data/food_store.dart';
import 'package:boardersbook/models/food_place.dart';
import 'package:boardersbook/repositories/food_photo_repository.dart';
import 'package:boardersbook/screens/food_detail_screen.dart';
import 'package:boardersbook/theme/app_theme.dart';
import 'package:boardersbook/widgets/food_card.dart';
import 'package:boardersbook/widgets/food_category_icon.dart';
import 'package:boardersbook/widgets/food_image.dart';

class _FakeFoodPhotoRepository implements FoodPhotoRepository {
  _FakeFoodPhotoRepository(this.result);

  final Map<String, FoodPhotos> result;

  @override
  Future<FoodPhotos> photosFor(String placeId) async =>
      result[placeId] ?? const FoodPhotos();
}

void _setPhoneSize(WidgetTester tester, double width) {
  tester.view.physicalSize = Size(width * 2, 844 * 2);
  tester.view.devicePixelRatio = 2;
}

Widget _detailApp() => MaterialApp(
  theme: AppTheme.lightTheme,
  home: const FoodDetailScreen(placeId: 'zest_pizza_burger'),
);

void main() {
  setUp(() {
    FoodStore.instance.resetForTesting();
    FoodPhotoRepository.instance = _FakeFoodPhotoRepository(const {});
  });

  tearDown(() {
    FoodPhotoRepository.resetForTesting();
  });

  for (final width in [390.0, 320.0]) {
    testWidgets('no-photo card and detail fallback fit at $width width', (
      tester,
    ) async {
      _setPhoneSize(tester, width);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: FoodCard(
              place: FoodStore.instance.places.first,
              onTap: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(FoodImage), findsOneWidget);
      expect(find.byKey(const ValueKey('food-photo-gallery')), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(_detailApp());
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('food-photo-gallery')), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('cover photo appears in the card and detail gallery pages', (
    tester,
  ) async {
    _setPhoneSize(tester, 390);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    FoodPhotoRepository.instance = _FakeFoodPhotoRepository({
      'zest_pizza_burger': const FoodPhotos(
        photos: [
          'assets/food/zest_pizza_burger_1.jpg',
          'assets/food/zest_pizza_burger_2.jpg',
        ],
      ),
    });

    await tester.pumpWidget(_detailApp());
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('food-photo-gallery')), findsOneWidget);
    expect(find.byKey(const ValueKey('food-photo-dot-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('food-photo-dot-1')), findsOneWidget);
    expect(find.byType(FoodImage), findsOneWidget);
  });

  testWidgets('failed asset image falls back to the category icon', (
    tester,
  ) async {
    _setPhoneSize(tester, 320);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 180,
            height: 112,
            child: FoodImage(
              path: 'assets/food/not-an-asset.jpg',
              placeName: 'Zest Pizza & Burger',
              category: FoodCategory.fastFood,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byIcon(foodCategoryIconFor(FoodCategory.fastFood)),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('menu photo section appears only when photos are available', (
    tester,
  ) async {
    _setPhoneSize(tester, 390);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_detailApp());
    await tester.pumpAndSettle();
    expect(find.text('Menu photo'), findsNothing);

    FoodPhotoRepository.instance = _FakeFoodPhotoRepository({
      'zest_pizza_burger': const FoodPhotos(
        menuPhotos: ['assets/food/zest_pizza_burger_menu_1.jpg'],
      ),
    });
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(_detailApp());
    await tester.pumpAndSettle();

    expect(find.text('Menu photo'), findsOneWidget);
    expect(find.byKey(const ValueKey('food-menu-photo-0')), findsOneWidget);
  });

  testWidgets('tapping a menu photo opens a zoomable viewer', (tester) async {
    _setPhoneSize(tester, 320);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    FoodPhotoRepository.instance = _FakeFoodPhotoRepository({
      'zest_pizza_burger': const FoodPhotos(
        menuPhotos: ['assets/food/zest_pizza_burger_menu_1.jpg'],
      ),
    });

    await tester.pumpWidget(_detailApp());
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('food-menu-photo-0')),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('food-menu-photo-0')));
    await tester.pumpAndSettle();

    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(find.bySemanticsLabel('Close photo viewer'), findsOneWidget);
  });

  test('asset manifest parsing separates and sorts photo names', () {
    final parsed = LocalAssetFoodPhotoRepository.parseAssetPaths(
      'zest_pizza_burger',
      const [
        'assets/food/zest_pizza_burger_3.webp',
        'assets/food/zest_pizza_burger_1.jpg',
        'assets/food/zest_pizza_burger_menu_2.PNG',
        'assets/food/zest_pizza_burger_menu_1.jpeg',
        'assets/food/zest_pizza_burger_notes.txt',
        'assets/food/zest_pizza_burger_extra_1.jpg',
        'assets/food/.gitkeep',
        'assets/food/beefry_1.jpg',
      ],
    );

    expect(parsed.photos, [
      'assets/food/zest_pizza_burger_1.jpg',
      'assets/food/zest_pizza_burger_3.webp',
    ]);
    expect(parsed.menuPhotos, [
      'assets/food/zest_pizza_burger_menu_1.jpeg',
      'assets/food/zest_pizza_burger_menu_2.PNG',
    ]);
  });
}
