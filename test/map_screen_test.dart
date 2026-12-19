// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:boardersbook/data/food_store.dart';
import 'package:boardersbook/data/map_locations.dart';
import 'package:boardersbook/data/mock_food_places.dart';
import 'package:boardersbook/models/food_place.dart';
import 'package:boardersbook/models/hostel.dart';
import 'package:boardersbook/screens/food_detail_screen.dart';
import 'package:boardersbook/screens/map_screen.dart';
import 'package:boardersbook/theme/app_theme.dart';

const testHostel = Hostel(
  id: 'test_hostel',
  name: 'Test Hostel',
  street: 'Park Road',
);
const testFood = FoodPlace(
  id: 'test_food',
  name: 'Test Food',
  category: FoodCategory.desi,
  description: '',
  area: 'Park Road',
  latitude: 33.658,
  longitude: 73.159,
);

Widget mapApp({
  List<Hostel> hostels = const [],
  List<FoodPlace> foodPlaces = const [],
  void Function(String)? onHostelTap,
  Map<String, MapLocation>? hostelLocations,
}) => MaterialApp(
  theme: AppTheme.lightTheme,
  home: MapScreen(
    hostels: hostels,
    foodPlaces: foodPlaces,
    onHostelTap: onHostelTap,
    hostelLocations: hostelLocations,
    useNetworkTiles: false,
  ),
);

void phoneSize(WidgetTester tester, {double width = 390}) {
  tester.view.physicalSize = Size(width * 2, 844 * 2);
  tester.view.devicePixelRatio = 2;
}

void main() {
  setUp(() => FoodStore.instance.resetForTesting());

  testWidgets('only places with coordinates create markers', (tester) async {
    phoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      mapApp(hostels: const [testHostel], foodPlaces: const [testFood]),
    );
    expect(find.bySemanticsLabel('Test Food, Food'), findsOneWidget);
    expect(find.bySemanticsLabel('Test Hostel, Hostel'), findsNothing);
    expect(
      find.text('Showing 1 of 2 places with a pinned location.'),
      findsOneWidget,
    );
  });

  testWidgets('default food map count includes the four pinned places', (
    tester,
  ) async {
    phoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const MapScreen(hostels: [], useNetworkTiles: false),
      ),
    );

    expect(
      find.text(
        'Showing 4 of 4 places with a pinned location. '
        'Some pins are approximate sample locations.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('shows both marker types for supplied coordinates', (
    tester,
  ) async {
    phoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final hostel = testHostel.copyWith(id: 'premium_hostels');
    await tester.pumpWidget(
      mapApp(
        hostels: [hostel],
        foodPlaces: const [testFood],
        hostelLocations: const {
          'premium_hostels': MapLocation(latitude: 33.657, longitude: 73.158),
        },
      ),
    );
    expect(
      find.text(
        'Showing 2 of 2 places with a pinned location. '
        'Some pins are approximate sample locations.',
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Test Hostel, Hostel'), findsOneWidget);
  });

  testWidgets('filters Food and Hostels markers', (tester) async {
    phoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(mapApp(foodPlaces: const [testFood]));
    await tester.tap(find.text('Hostels'));
    await tester.pumpAndSettle();
    expect(
      find.text('Showing 0 of 1 places with a pinned location.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Food'));
    await tester.pumpAndSettle();
    expect(
      find.text('Showing 1 of 1 places with a pinned location.'),
      findsOneWidget,
    );
  });

  testWidgets('food marker opens sheet and details', (tester) async {
    phoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(mapApp(foodPlaces: const [testFood]));
    await tester.tap(find.bySemanticsLabel('Test Food, Food'));
    await tester.pumpAndSettle();
    expect(find.text('View details'), findsOneWidget);
    await tester.tap(find.text('View details'));
    await tester.pumpAndSettle();
    expect(find.byType(FoodDetailScreen), findsOneWidget);
  });

  testWidgets('hostel marker calls callback', (tester) async {
    phoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var tappedId = '';
    final hostel = testHostel.copyWith(id: 'premium_hostels');
    await tester.pumpWidget(
      mapApp(
        hostels: [hostel],
        onHostelTap: (id) => tappedId = id,
        hostelLocations: const {
          'premium_hostels': MapLocation(latitude: 33.657, longitude: 73.158),
        },
      ),
    );
    await tester.tap(find.bySemanticsLabel('Test Hostel, Hostel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View details'));
    expect(tappedId, 'premium_hostels');
  });

  testWidgets('no pinned places and narrow layouts do not crash', (
    tester,
  ) async {
    for (final width in [390.0, 320.0]) {
      phoneSize(tester, width: width);
      await tester.pumpWidget(mapApp(hostels: const [testHostel]));
      await tester.pumpAndSettle();
      expect(
        find.text('Showing 0 of 1 places with a pinned location.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }
  });

  testWidgets('sample hostel pins are labeled as approximate', (tester) async {
    phoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      mapApp(hostels: [testHostel.copyWith(id: 'premium_hostels')]),
    );

    expect(
      find.text(
        'Showing 1 of 1 places with a pinned location. '
        'Some pins are approximate sample locations.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('verified Zest location alone is not labeled as a sample pin', (
    tester,
  ) async {
    phoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      mapApp(foodPlaces: [FoodStore.instance.places.first]),
    );

    expect(
      find.text('Showing 1 of 1 places with a pinned location.'),
      findsOneWidget,
    );
  });

  testWidgets('sample food pins are labeled as approximate', (tester) async {
    phoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      mapApp(
        foodPlaces: [
          mockFoodPlaces.firstWhere((place) => place.id == 'beefry'),
        ],
      ),
    );

    expect(
      find.text(
        'Showing 1 of 1 places with a pinned location. '
        'Some pins are approximate sample locations.',
      ),
      findsOneWidget,
    );
  });
}
