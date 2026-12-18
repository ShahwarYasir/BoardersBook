import '../models/food_place.dart';

// Public listings provide some names, areas and categories; some entries below
// also use sample menus, prices and coordinates that are not verified.
// Sources: https://www.snabb.pk/islamabad/chak-shahzad and
// https://yandex.com/maps/org/zest_pizza_burger_park_road_hostel_city/50090104428/.
final List<FoodPlace> mockFoodPlaces = [
  const FoodPlace(
    id: 'zest_pizza_burger',
    name: 'Zest Pizza & Burger',
    category: FoodCategory.fastFood,
    description: '',
    area: 'Hostel City, Park Road',
    latitude: 33.657826,
    longitude: 73.158922,
    openingHours: 'Opens 11:00 AM',
    isSampleData: true,
    menu: [
      FoodMenuItem(name: 'Chicken burger', price: 450),
      FoodMenuItem(name: 'Zinger burger', price: 520),
      FoodMenuItem(name: 'Fries', price: 200),
      FoodMenuItem(name: 'Small pizza', price: 700),
      FoodMenuItem(name: 'Soft drink', price: 100),
    ],
  ),
  const FoodPlace(
    id: 'crusteez',
    name: 'Crusteez',
    category: FoodCategory.bakery,
    description: 'Juices, bakery, chai.',
    area: 'Park Road (PSO Abid Filling Station)',
    latitude: 33.65600,
    longitude: 73.15650,
    isSampleData: true,
    menu: [
      FoodMenuItem(name: 'Fresh juice', price: 250),
      FoodMenuItem(name: 'Chai', price: 120),
      FoodMenuItem(name: 'Chicken pattie', price: 180),
      FoodMenuItem(name: 'Cake slice', price: 350),
    ],
  ),
  const FoodPlace(
    id: 'chaaye_khana',
    name: 'Chaaye Khana',
    category: FoodCategory.fastFood,
    description: 'Bakery, juices.',
    area: 'Gardenia Hub, Park Road',
    latitude: 33.65640,
    longitude: 73.15710,
    isSampleData: true,
    menu: [
      FoodMenuItem(name: 'Chai', price: 150),
      FoodMenuItem(name: 'Chicken sandwich', price: 450),
      FoodMenuItem(name: 'Chocolate cake slice', price: 400),
    ],
  ),
  const FoodPlace(
    id: 'simply_sufi_xprs',
    name: 'Simply Sufi Xprs',
    category: FoodCategory.fastFood,
    description: 'Burgers.',
    area: 'Park Road',
    latitude: 33.65670,
    longitude: 73.16050,
    isSampleData: true,
    menu: [
      FoodMenuItem(name: 'Chicken burger', price: 420),
      FoodMenuItem(name: 'Fries', price: 200),
      FoodMenuItem(name: 'Soft drink', price: 100),
    ],
  ),
  const FoodPlace(
    id: 'new_koshar',
    name: 'New Koshar',
    category: FoodCategory.fastFood,
    description: 'Burgers.',
    area: 'Park Road',
    latitude: 33.65880,
    longitude: 73.15840,
    isSampleData: true,
    menu: [
      FoodMenuItem(name: 'Beef burger', price: 500),
      FoodMenuItem(name: 'Chicken burger', price: 400),
      FoodMenuItem(name: 'Fries', price: 180),
    ],
  ),
  // Name and area from the owner's local knowledge; category, menu, prices
  // and coordinates are sample values.
  const FoodPlace(
    id: 'beefry',
    name: 'Beefry',
    category: FoodCategory.fastFood,
    // Category is a placeholder until verified.
    categoryIsSample: true,
    description: '',
    area: 'Hostel City, Park Road',
    latitude: 33.65810,
    longitude: 73.15990,
    isSampleData: true,
    menu: [
      FoodMenuItem(name: 'Beef burger', price: 600),
      FoodMenuItem(name: 'Chicken burger', price: 450),
      FoodMenuItem(name: 'Loaded fries', price: 350),
      FoodMenuItem(name: 'Soft drink', price: 100),
    ],
  ),
  const FoodPlace(
    id: 'gb_trios',
    name: 'GB Trios',
    category: FoodCategory.fastFood,
    // Category is a placeholder until verified.
    categoryIsSample: true,
    description: '',
    area: 'Hostel City, Park Road',
    latitude: 33.65750,
    longitude: 73.15860,
    isSampleData: true,
    menu: [
      FoodMenuItem(name: 'Chicken roll', price: 350),
      FoodMenuItem(name: 'Zinger wrap', price: 420),
      FoodMenuItem(name: 'Fries', price: 200),
      FoodMenuItem(name: 'Cold drink', price: 100),
    ],
  ),
  const FoodPlace(
    id: 'makhan_malai_restaurant',
    name: 'Makhan Malai Restaurant',
    category: FoodCategory.desi,
    description: 'Karahi, BBQ.',
    area: '5-km Park Road',
    menu: [],
  ),
  const FoodPlace(
    id: 'hujra_restaurant',
    name: 'Hujra Restaurant',
    category: FoodCategory.desi,
    description: 'BBQ, biryani, karahi.',
    area: 'Street 5, Chatta Bakhtawar',
    menu: [],
  ),
  const FoodPlace(
    id: 'the_smoke_cafe',
    name: 'The Smoke Cafe',
    category: FoodCategory.cafe,
    description: 'Karahi, chai.',
    area: 'Royal Avenue',
    menu: [],
  ),
];
