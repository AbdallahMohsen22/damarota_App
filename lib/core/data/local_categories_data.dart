/// Local Categories Data
/// This file contains hardcoded category and subcategory data
/// to avoid server calls for getting SubCategoryId

class LocalCategoriesData {
  /// Main Categories Map: ID -> Name
  static const Map<int, String> mainCategories = {
    1: 'Trade',
    2: 'Rental',
    3: 'Professions',
    4: 'Services',
    5: 'Industry',
    6: 'Import',
    7: 'Export',
    8: 'Deals',
    9: 'Investment',
    10: 'Jobs',
    11: 'Marketing',
  };

  /// Sub Categories List: [id, name, mainCategoryId]
  static const List<Map<String, dynamic>> subCategories = [
    {'id': 1, 'name': 'Motor', 'mainCategoryId': 1},
    {'id': 2, 'name': 'Parts', 'mainCategoryId': 1},
    {'id': 3, 'name': 'Number Plates', 'mainCategoryId': 1},
    {'id': 4, 'name': 'Tires', 'mainCategoryId': 1},
    {'id': 5, 'name': 'Rims', 'mainCategoryId': 1},
    {'id': 6, 'name': 'Batteries', 'mainCategoryId': 1},
    {'id': 7, 'name': 'Oils', 'mainCategoryId': 1},
    {'id': 8, 'name': 'Glass', 'mainCategoryId': 1},
    {'id': 9, 'name': 'Keys', 'mainCategoryId': 1},
    {'id': 10, 'name': 'Accessories', 'mainCategoryId': 1},
    {'id': 11, 'name': 'Material', 'mainCategoryId': 1},
    {'id': 12, 'name': 'Tools & Equipment', 'mainCategoryId': 1},
    {'id': 13, 'name': 'Car Models', 'mainCategoryId': 1},
    {'id': 14, 'name': 'Car Furniture', 'mainCategoryId': 1},
    {'id': 15, 'name': 'Kids Car', 'mainCategoryId': 1},
    {'id': 16, 'name': 'Motor', 'mainCategoryId': 2},
    {'id': 17, 'name': 'Storage Motors', 'mainCategoryId': 2},
    {'id': 18, 'name': 'Delivery', 'mainCategoryId': 2},
    {'id': 19, 'name': 'Repair', 'mainCategoryId': 3},
    {'id': 20, 'name': 'Modification', 'mainCategoryId': 3},
    {'id': 21, 'name': 'Care', 'mainCategoryId': 3},
    {'id': 22, 'name': 'Upholstery', 'mainCategoryId': 3},
    {'id': 23, 'name': 'Wash', 'mainCategoryId': 3},
    {'id': 24, 'name': 'Inspection', 'mainCategoryId': 3},
    {'id': 25, 'name': 'Evaluation', 'mainCategoryId': 3},
    {'id': 26, 'name': 'Shipping', 'mainCategoryId': 4},
    {'id': 27, 'name': 'Transportation', 'mainCategoryId': 4},
    {'id': 28, 'name': 'Clearance', 'mainCategoryId': 4},
    {'id': 29, 'name': 'Cars Gate', 'mainCategoryId': 4},
    {'id': 30, 'name': 'Insurance', 'mainCategoryId': 4},
    {'id': 31, 'name': 'Warranty', 'mainCategoryId': 4},
    {'id': 32, 'name': 'Loans', 'mainCategoryId': 4},
    {'id': 33, 'name': 'Disputes', 'mainCategoryId': 4},
    {'id': 34, 'name': 'Courses', 'mainCategoryId': 4},
    {'id': 35, 'name': 'Parts', 'mainCategoryId': 5},
    {'id': 36, 'name': 'Tires', 'mainCategoryId': 5},
    {'id': 37, 'name': 'Rims', 'mainCategoryId': 5},
    {'id': 38, 'name': 'Batteries', 'mainCategoryId': 5},
    {'id': 39, 'name': 'Oils', 'mainCategoryId': 5},
    {'id': 40, 'name': 'Glass', 'mainCategoryId': 5},
    {'id': 41, 'name': 'Accessories', 'mainCategoryId': 5},
    {'id': 42, 'name': 'Material', 'mainCategoryId': 5},
    {'id': 43, 'name': 'Tools & Equipment', 'mainCategoryId': 5},
    {'id': 44, 'name': 'Car Models', 'mainCategoryId': 5},
    {'id': 45, 'name': 'Car Furniture', 'mainCategoryId': 5},
    {'id': 46, 'name': 'Kids Car', 'mainCategoryId': 5},
    {'id': 47, 'name': 'Motors', 'mainCategoryId': 6},
    {'id': 48, 'name': 'Parts', 'mainCategoryId': 6},
    {'id': 49, 'name': 'Tires', 'mainCategoryId': 6},
    {'id': 50, 'name': 'Rims', 'mainCategoryId': 6},
    {'id': 51, 'name': 'Batteries', 'mainCategoryId': 6},
    {'id': 52, 'name': 'Oils', 'mainCategoryId': 6},
    {'id': 53, 'name': 'Glass', 'mainCategoryId': 6},
    {'id': 54, 'name': 'Accessories', 'mainCategoryId': 6},
    {'id': 55, 'name': 'Material', 'mainCategoryId': 6},
    {'id': 56, 'name': 'Tools & Equipment', 'mainCategoryId': 6},
    {'id': 57, 'name': 'Car Models', 'mainCategoryId': 6},
    {'id': 58, 'name': 'Car Furniture', 'mainCategoryId': 6},
    {'id': 59, 'name': 'Kids Car', 'mainCategoryId': 6},
    {'id': 60, 'name': 'Motors', 'mainCategoryId': 7},
    {'id': 61, 'name': 'Parts', 'mainCategoryId': 7},
    {'id': 62, 'name': 'Tires', 'mainCategoryId': 7},
    {'id': 63, 'name': 'Rims', 'mainCategoryId': 7},
    {'id': 64, 'name': 'Batteries', 'mainCategoryId': 7},
    {'id': 65, 'name': 'Oils', 'mainCategoryId': 7},
    {'id': 66, 'name': 'Glass', 'mainCategoryId': 7},
    {'id': 67, 'name': 'Accessories', 'mainCategoryId': 7},
    {'id': 68, 'name': 'Material', 'mainCategoryId': 7},
    {'id': 69, 'name': 'Tools & Equipment', 'mainCategoryId': 7},
    {'id': 70, 'name': 'Car Models', 'mainCategoryId': 7},
    {'id': 71, 'name': 'Car Furniture', 'mainCategoryId': 7},
    {'id': 72, 'name': 'Kids Car', 'mainCategoryId': 7},
    {'id': 73, 'name': 'Motors', 'mainCategoryId': 8},
    {'id': 74, 'name': 'Parts', 'mainCategoryId': 8},
    {'id': 75, 'name': 'Tires', 'mainCategoryId': 8},
    {'id': 76, 'name': 'Rims', 'mainCategoryId': 8},
    {'id': 77, 'name': 'Batteries', 'mainCategoryId': 8},
    {'id': 78, 'name': 'Oils', 'mainCategoryId': 8},
    {'id': 79, 'name': 'Glass', 'mainCategoryId': 8},
    {'id': 80, 'name': 'Accessories', 'mainCategoryId': 8},
    {'id': 81, 'name': 'Material', 'mainCategoryId': 8},
    {'id': 82, 'name': 'Tools & Equipment', 'mainCategoryId': 8},
    {'id': 83, 'name': 'Car Models', 'mainCategoryId': 8},
    {'id': 84, 'name': 'Car Furniture', 'mainCategoryId': 8},
    {'id': 85, 'name': 'Kids Car', 'mainCategoryId': 8},
    {'id': 86, 'name': 'Trade', 'mainCategoryId': 9},
    {'id': 87, 'name': 'Rental', 'mainCategoryId': 9},
    {'id': 88, 'name': 'Professional', 'mainCategoryId': 9},
    {'id': 89, 'name': 'Services', 'mainCategoryId': 9},
    {'id': 90, 'name': 'Industrial', 'mainCategoryId': 9},
  ];

  /// Get SubCategoryId by MainCategoryName and SubCategoryName
  /// Returns null if not found
  static int? getSubCategoryIdByNames(
    String mainCategoryName,
    String subCategoryName,
  ) {
    // Normalize names (trim and case-insensitive)
    final normalizedMainName = mainCategoryName.trim().toLowerCase();
    final normalizedSubName = subCategoryName.trim().toLowerCase();

    // Find main category ID by name
    int? mainCategoryId;
    mainCategories.forEach((id, name) {
      if (name.toLowerCase() == normalizedMainName) {
        mainCategoryId = id;
      }
    });

    if (mainCategoryId == null) {
      print("❌ MainCategory '$mainCategoryName' not found");
      return null;
    }

    // Find subcategory by name and mainCategoryId
    for (var subCat in subCategories) {
      final subCatName = (subCat['name'] as String).toLowerCase();
      final subCatMainId = subCat['mainCategoryId'] as int;

      if (subCatName == normalizedSubName && subCatMainId == mainCategoryId) {
        final subCategoryId = subCat['id'] as int;
        print("✅ Found SubCategoryId: $subCategoryId for '$mainCategoryName' / '$subCategoryName'");
        return subCategoryId;
      }
    }

    print("❌ SubCategory '$subCategoryName' not found for MainCategory '$mainCategoryName'");
    return null;
  }

  /// Get MainCategoryId by name
  static int? getMainCategoryIdByName(String mainCategoryName) {
    final normalizedName = mainCategoryName.trim().toLowerCase();
    
    for (var entry in mainCategories.entries) {
      if (entry.value.toLowerCase() == normalizedName) {
        return entry.key;
      }
    }
    
    return null;
  }

  /// Get all SubCategories for a MainCategory
  static List<Map<String, dynamic>> getSubCategoriesByMainCategoryId(int mainCategoryId) {
    return subCategories
        .where((sub) => sub['mainCategoryId'] == mainCategoryId)
        .toList();
  }
}

