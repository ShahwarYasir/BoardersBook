import '../models/food_place.dart';

// Place names, areas and categories from public listings (see sources).
// Coordinates only where noted. Menus and prices are only what I entered.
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
    menu: [],
  ),
  const FoodPlace(
    id: 'crusteez',
    name: 'Crusteez',
    category: FoodCategory.bakery,
    description: 'Juices, bakery, chai.',
    area: 'Park Road (PSO Abid Filling Station)',
    menu: [],
  ),
  const FoodPlace(
    id: 'chaaye_khana',
    name: 'Chaaye Khana',
    category: FoodCategory.fastFood,
    description: 'Bakery, juices.',
    area: 'Gardenia Hub, Park Road',
    menu: [],
  ),
  const FoodPlace(
    id: 'simply_sufi_xprs',
    name: 'Simply Sufi Xprs',
    category: FoodCategory.fastFood,
    description: 'Burgers.',
    area: 'Park Road',
    menu: [],
  ),
  const FoodPlace(
    id: 'new_koshar',
    name: 'New Koshar',
    category: FoodCategory.fastFood,
    description: 'Burgers.',
    area: 'Park Road',
    menu: [],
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
