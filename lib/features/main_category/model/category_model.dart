class Category {
  /// ترجمة ثابتة للأسماء الإنجليزية للعربية (للفئات الرئيسية والفرعية)
  static const Map<String, String> _categoryArabicNames = {
    'Trade': 'تجارة',
    'Rental': 'إيجار',
    'Professions': 'مهن',
    'Services': 'خدمات',
    'Industry': 'صناعة',
    'Import': 'استيراد',
    'Export': 'تصدير',
    'Deals': 'صفقات',
    'Investment': 'استثمار',
    'Jobs': 'وظائف',
    'Marketing': 'تسويق',
  };

  final int id;
  final String name;
  final String image;
  final int count;
  final List<Category>? subCategories;
  final bool isHide;
  final String? arabicName;

  Category({
    required this.id,
    required this.name,
    required this.image,
    required this.count,
    this.subCategories,
    required this.isHide,
    this.arabicName,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    final name = json['name'] as String? ?? '';
    return Category(
      id: json['id'],
      name: name,
      image: json['image'],
      count: json['count'],
      subCategories: json['subCategories'] != null
          ? (json['subCategories'] as List)
              .map((sub) => Category.fromJson(sub))
              .toList()
          : null,
      isHide: json['isHide'] == 1 || json['isHide'] == true,
      arabicName: _categoryArabicNames[name],
    );
  }
}
