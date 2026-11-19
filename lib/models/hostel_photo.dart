enum PhotoCategory {
  building,
  single,
  bi,
  tri,
  fourSeater,
  washroom,
  mess,
  menu,
  other;

  String get label {
    switch (this) {
      case PhotoCategory.building:
        return 'Building';
      case PhotoCategory.single:
        return 'Single room';
      case PhotoCategory.bi:
        return 'Bi sharing';
      case PhotoCategory.tri:
        return 'Tri sharing';
      case PhotoCategory.fourSeater:
        return '4-Seater';
      case PhotoCategory.washroom:
        return 'Washrooms';
      case PhotoCategory.mess:
        return 'Mess';
      case PhotoCategory.menu:
        return 'Menu';
      case PhotoCategory.other:
        return 'Other';
    }
  }
}

class HostelPhoto {
  final String path;
  final PhotoCategory category;
  final int order;

  const HostelPhoto({
    required this.path,
    required this.category,
    required this.order,
  });
}
