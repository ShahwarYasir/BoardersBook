import 'hostel.dart';

enum FoodCategory {
  desi,
  fastFood,
  cafe,
  bakery,
  chinese;

  String get label {
    switch (this) {
      case FoodCategory.desi:
        return 'Desi';
      case FoodCategory.fastFood:
        return 'Fast food';
      case FoodCategory.cafe:
        return 'Cafe';
      case FoodCategory.bakery:
        return 'Bakery';
      case FoodCategory.chinese:
        return 'Chinese';
    }
  }
}

enum PriceLevel {
  budget,
  medium,
  premium;

  String get label {
    switch (this) {
      case PriceLevel.budget:
        return 'Rs';
      case PriceLevel.medium:
        return 'Rs Rs';
      case PriceLevel.premium:
        return 'Rs Rs Rs';
    }
  }
}

class FoodMenuItem {
  final String name;
  final int price;
  final String? note;

  const FoodMenuItem({required this.name, required this.price, this.note});
}

class FoodReviewItem {
  final String reviewerName;
  final String initials;
  final String relativeDate;
  final double overall;
  final int taste;
  final int hygiene;
  final int value;
  final String comment;

  const FoodReviewItem({
    required this.reviewerName,
    required this.initials,
    required this.relativeDate,
    required this.overall,
    required this.taste,
    required this.hygiene,
    required this.value,
    required this.comment,
  });
}

class FoodPlace {
  final String id;
  final String name;
  final FoodCategory category;
  final String description;
  final String area;
  final double? latitude;
  final double? longitude;
  final PriceLevel? priceLevel;
  final String? openingHours;
  final List<FoodMenuItem> menu;
  final bool isSampleData;
  final bool categoryIsSample;
  final double? ratingAverage;
  final int reviewCount;
  final List<FoodReviewItem> reviews;
  final List<RatingCategory> ratingBreakdown;

  const FoodPlace({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.area,
    this.latitude,
    this.longitude,
    this.priceLevel,
    this.openingHours,
    this.menu = const [],
    this.isSampleData = false,
    this.categoryIsSample = false,
    this.ratingAverage,
    this.reviewCount = 0,
    this.reviews = const [],
    this.ratingBreakdown = const [],
  });

  FoodPlace copyWith({
    String? id,
    String? name,
    FoodCategory? category,
    String? description,
    String? area,
    double? latitude,
    double? longitude,
    PriceLevel? priceLevel,
    String? openingHours,
    List<FoodMenuItem>? menu,
    bool? isSampleData,
    bool? categoryIsSample,
    double? ratingAverage,
    int? reviewCount,
    List<FoodReviewItem>? reviews,
    List<RatingCategory>? ratingBreakdown,
  }) {
    return FoodPlace(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      area: area ?? this.area,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      priceLevel: priceLevel ?? this.priceLevel,
      openingHours: openingHours ?? this.openingHours,
      menu: menu ?? this.menu,
      isSampleData: isSampleData ?? this.isSampleData,
      categoryIsSample: categoryIsSample ?? this.categoryIsSample,
      ratingAverage: ratingAverage ?? this.ratingAverage,
      reviewCount: reviewCount ?? this.reviewCount,
      reviews: reviews ?? this.reviews,
      ratingBreakdown: ratingBreakdown ?? this.ratingBreakdown,
    );
  }

  int? get startingPrice {
    if (menu.isEmpty) return null;
    var lowest = menu.first.price;
    for (final item in menu) {
      if (item.price < lowest) lowest = item.price;
    }
    return lowest;
  }

  bool get hasLocation => latitude != null && longitude != null;

  String get displayCategoryLabel =>
      '${category.label}${categoryIsSample ? ' (sample)' : ''}';
}
