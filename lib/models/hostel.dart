enum Gender {
  boys,
  girls,
  mixed,
}

enum RoomType {
  single,
  bi,
  tri,
  fourSeater;

  String get label {
    switch (this) {
      case RoomType.single:
        return 'Single room';
      case RoomType.bi:
        return 'Bi sharing';
      case RoomType.tri:
        return 'Tri sharing';
      case RoomType.fourSeater:
        return '4-Seater';
    }
  }

  String get shortLabel {
    switch (this) {
      case RoomType.single:
        return 'Single';
      case RoomType.bi:
        return 'Bi';
      case RoomType.tri:
        return 'Tri';
      case RoomType.fourSeater:
        return '4-Seater';
    }
  }
}

class RoomOption {
  final RoomType type;
  final int monthlyRent;
  final int deposit;

  const RoomOption({
    required this.type,
    required this.monthlyRent,
    required this.deposit,
  });

  int get firstMonthTotal => monthlyRent + deposit;
}

class RatingCategory {
  final String label;
  final double score;
  final double fraction;

  const RatingCategory({
    required this.label,
    required this.score,
    required this.fraction,
  });
}

class ReviewItem {
  final String reviewerName;
  final String initials;
  final String relativeDate;
  final double overall;
  final int cleanliness;
  final int food;
  final int security;
  final int value;
  final String comment;
  final bool verified;

  const ReviewItem({
    required this.reviewerName,
    required this.initials,
    required this.relativeDate,
    required this.overall,
    required this.cleanliness,
    required this.food,
    required this.security,
    required this.value,
    required this.comment,
    this.verified = false,
  });

  // Backward compatibility getters
  String get authorName => reviewerName;
  String get authorInitials => initials;
  String get date => relativeDate;
  double get rating => overall;
  String get text => comment;
  bool get isVerified => verified;
}

class Hostel {
  final String id;
  final String name;
  final Gender? gender;
  final String street;
  final String? landmark;
  final int? floor;
  final String? description;
  final double? latitude;
  final double? longitude;
  final List<RoomOption> rooms;
  final List<String> amenities;
  final double? ratingAverage;
  final int reviewCount;
  final List<ReviewItem> reviews;
  final List<RatingCategory> ratingBreakdown;

  const Hostel({
    required this.id,
    required this.name,
    this.gender,
    required this.street,
    this.landmark,
    this.floor,
    this.description,
    this.latitude,
    this.longitude,
    this.rooms = const [],
    this.amenities = const [],
    this.ratingAverage,
    this.reviewCount = 0,
    this.reviews = const [],
    this.ratingBreakdown = const [],
  });

  Hostel copyWith({
    String? id,
    String? name,
    Gender? gender,
    String? street,
    String? landmark,
    int? floor,
    String? description,
    double? latitude,
    double? longitude,
    List<RoomOption>? rooms,
    List<String>? amenities,
    double? ratingAverage,
    int? reviewCount,
    List<ReviewItem>? reviews,
    List<RatingCategory>? ratingBreakdown,
  }) {
    return Hostel(
      id: id ?? this.id,
      name: name ?? this.name,
      gender: gender ?? this.gender,
      street: street ?? this.street,
      landmark: landmark ?? this.landmark,
      floor: floor ?? this.floor,
      description: description ?? this.description,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      rooms: rooms ?? this.rooms,
      amenities: amenities ?? this.amenities,
      ratingAverage: ratingAverage ?? this.ratingAverage,
      reviewCount: reviewCount ?? this.reviewCount,
      reviews: reviews ?? this.reviews,
      ratingBreakdown: ratingBreakdown ?? this.ratingBreakdown,
    );
  }

  /// The room with the lowest monthlyRent, or null if rooms is empty.
  RoomOption? get startingRoom {
    if (rooms.isEmpty) return null;
    RoomOption lowest = rooms.first;
    for (final room in rooms) {
      if (room.monthlyRent < lowest.monthlyRent) {
        lowest = room;
      }
    }
    return lowest;
  }

  /// "Street 5" or "Street 5 · COMSATS University" when a landmark exists.
  String get locationLabel {
    if (landmark != null && landmark!.trim().isNotEmpty) {
      return '$street · $landmark';
    }
    return street;
  }

  /// Rooms sorted in display order: single, bi, tri, fourSeater.
  List<RoomOption> get sortedRooms {
    final list = List<RoomOption>.from(rooms);
    list.sort((a, b) => a.type.index.compareTo(b.type.index));
    return list;
  }
}
