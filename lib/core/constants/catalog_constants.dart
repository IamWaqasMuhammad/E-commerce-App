/// Standard 4-state UI status for data-driven screens.
enum ViewState { loading, empty, error, data }

/// Immutable data model for a curated category department tile.
class CategoryDepartment {
  const CategoryDepartment({
    required this.editionCode,
    required this.title,
    required this.itemCountLabel,
    required this.disciplineGroup,
    required this.searchKeyword,
    required this.imageAsset,
    this.genderFilter,
    this.typeFilter,
  });

  final String editionCode;
  final String title;
  final String itemCountLabel;
  final String disciplineGroup;
  final String searchKeyword;
  final String imageAsset;
  final String? genderFilter;
  final String? typeFilter;
}

/// Static UI filter labels and search chips (no mock product or order data).
abstract final class CatalogConstants {
  static const List<String> homeFilterChips = <String>[
    'ALL',
    'NEW IN',
    'SHIRT',
    'DRESS',
    'PANT',
    'FOOTWEAR',
    'ACCESSORIES',
  ];

  static const List<String> categoryDisciplineChips = <String>[
    'ALL DISCIPLINES',
    'APPAREL',
    'LEATHERGOODS',
  ];

  static const List<String> searchSuggestions = <String>[
    'dress',
    'shirt',
    'leather',
    'footwear',
  ];

  static const List<String> popularTrends = <String>[
    'Midi dress',
    'Leather tote',
    'Denim',
    'Sneakers',
  ];
}
