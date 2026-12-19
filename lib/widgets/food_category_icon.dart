// ignore: deprecated_member_use
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/food_place.dart';

IconData foodCategoryIconFor(FoodCategory category) {
  switch (category) {
    case FoodCategory.desi:
      return LucideIcons.utensils;
    case FoodCategory.fastFood:
      return LucideIcons.hamburger;
    case FoodCategory.cafe:
      return LucideIcons.coffee;
    case FoodCategory.bakery:
      return LucideIcons.croissant;
    case FoodCategory.chinese:
      return LucideIcons.soup;
  }
}
