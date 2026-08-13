import 'package:flutter/material.dart';

/// Centralized English -> Arabic display labels for the fixed option lists
/// used in Add/Edit Post dropdowns (fuel, transmission, colors, damage
/// types, selling country, warranty, payment method, rent type, etc.).
///
/// DISPLAY-ONLY: the raw English string keeps being used as the dropdown's
/// underlying value/selectedValue/onChanged payload everywhere — nothing
/// submitted to the API changes. Only the rendered label swaps by locale.
///
/// Usage: pass `PostFormOptionLabels.translate` as `optionLabelBuilder` on
/// any `CustomDropdown`, or call it manually inside a `selectedItemBuilder`
/// / item `Text` for raw `DropdownButtonFormField`s.
class PostFormOptionLabels {
  PostFormOptionLabels._();

  static const Map<String, String> _arabic = {
    // Fuel
    'Petrol': 'بنزين',
    'Diesel': 'ديزل',
    'Hybrid': 'هايبرد',
    'Electric': 'كهربائي',

    // Transmission
    'AT': 'أوتوماتيك', 'MT': 'يدوي',

    // Drive System
    'FWD': 'دفع أمامي', 'RWD': 'دفع خلفي', 'AWD': 'دفع كلي',
    '2WD': 'دفع ثنائي', '4WD': 'دفع رباعي',

    // Engine Aspirated
    'Turbo': 'تيربو', 'Twin-Turbo': 'تيربو مزدوج',
    'Turbocharged': 'تيربو تشارج', 'Supercharged': 'سوبر تشارج',
    'Naturally': 'سحب طبيعي',

    // Kilometres/Miles
    'Kms': 'كم', 'Mile': 'ميل',

    // Regional Specs
    'Middle East': 'الشرق الأوسط', 'North America': 'أمريكا الشمالية',
    'Europe': 'أوروبا', 'Asia': 'آسيا', 'Africa': 'أفريقيا',
    'Australia': 'أستراليا', 'Latin America': 'أمريكا اللاتينية',
    'GCC': 'دول الخليج', 'American': 'أمريكي', 'Canadian': 'كندي',
    'European': 'أوروبي', 'Japanese': 'ياباني', 'Korean': 'كوري',
    'Chinese': 'صيني',

    // Motor World (raw values used by motorWorldToBodyType)
    'High performance Motors': 'سيارات الأداء العالي',
    'Old Motors': 'السيارات القديمة',
    'Light and Medium Motors': 'المركبات الخفيفة والمتوسطة',
    'Commercial Motors': 'المركبات التجارية',
    'Special Motors': 'المركبات الخاصة',
    'Modified & Custom Motors': 'مركبات مخصصة',
    'Modified Motors': 'مركبات معدلة',
    'Terrain Motors': 'مركبات تضاريس',
    'Powersports Motors': 'مركبات رياضية',
    'Service Motors': 'مركبات خدمية',
    'Recreation Motors': 'مركبات ترفيهية',
    'Heavy Motors': 'المركبات الثقيلة',

    // Body Type
    'Grand Tourer': 'جراند تورر', 'Super Sport': 'سوبر سبورت',
    'Classic Cars': 'سيارات كلاسيك', 'Micro': 'مايكرو', 'Hatch': 'هاتشباك',
    'Cuv': 'سي يو في', 'Mpv': 'سيارة عائلية', 'Suv': 'دفع رباعي',
    'Pick': 'بيك أب', 'Coupe': 'كوبيه', 'Convertible': 'قابلة للتحويل',
    'Sedan': 'سيدان', 'Station': 'ستيشن', 'Limousine': 'ليموزين',
    'Minivan': 'ميني فان', 'Van': 'فان', 'Caravan': 'كارافان',
    'Minibus': 'ميني باص', 'Bus': 'أتوبيس', 'Ambulance': 'إسعاف',
    'Special Purpose': 'أغراض خاصة', 'Modified Cars': 'سيارات معدلة',
    'ATV': 'دراجة رباعية', '3 Wheels': '3 عجلات', 'UTV': 'يو تي في',
    'Jet Water': 'جت سكي', 'Sigh Seeing': 'جولات سياحية',
    'Golf Cart': 'عربة جولف', 'Truck': 'شاحنة', 'Trailer': 'مقطورة',
    'Equipment': 'معدات',

    // Colors
    'Black': 'أسود', 'White': 'أبيض', 'Gray': 'رمادي', 'Blue': 'أزرق',
    'Silver': 'فضي', 'Red': 'أحمر', 'Gold': 'ذهبي', 'Burgundy': 'عنابي',
    'Green': 'أخضر', 'Brown': 'بني', 'Orange': 'برتقالي', 'Yellow': 'أصفر',
    'Bronze': 'برونزي', 'Pink': 'وردي', 'Beige': 'بيج', 'Teal': 'تركواز',
    'Maroon': 'خمري', 'Purple': 'بنفسجي', 'Tan': 'بني فاتح',
    'Other Color': 'لون آخر',

    // Steering Side
    'Left-hand drive': 'مقود يسار', 'Right-hand drive': 'مقود يمين',

    // Damage (primary/secondary)
    'None': 'لا يوجد', 'All': 'الكل', 'Front': 'أمامي',
    'Front Right': 'أمامي يمين', 'Front Left': 'أمامي يسار',
    'Rear': 'خلفي', 'Rear Right': 'خلفي يمين', 'Rear Left': 'خلفي يسار',
    'Right side': 'الجانب الأيمن', 'Left Side': 'الجانب الأيسر',
    'Roof': 'السقف', 'Chassis': 'الشاسيه', 'Gearbox': 'ناقل الحركة',
    'Engine': 'المحرك', 'Suspension': 'نظام التعليق',
    'Mechanical': 'ميكانيكي', 'Electrical': 'كهربائي',
    'Interior': 'داخلي', 'Body': 'الهيكل', 'Doors': 'الأبواب',
    'Steering': 'المقود', 'Dashboard': 'لوحة القيادة',

    // Loss Type
    'Drowned': 'غرق', 'Burned': 'حريق', 'Stored': 'مخزن',
    'Accident': 'حادث', 'Violations': 'مخالفات',

    // Selling Country / Warranty / Payment Method / Rent Type
    'Selling In UAE only': 'البيع داخل الإمارات فقط',
    'Selling To Export only': 'البيع للتصدير فقط',
    'UAE & Export Selling': 'البيع داخل الإمارات والتصدير',
    'UAE Agent Warranty': 'ضمان وكيل الإمارات',
    'Certified Warranty': 'ضمان معتمد',
    'Seller Warranty Until Registration': 'ضمان البائع حتى التسجيل',
    'Seller Warranty Until Delivery': 'ضمان البائع حتى التسليم',
    'Cash Payment': 'دفع نقدي', 'Bank Loan': 'قرض بنكي',
    'Personal Cheques': 'شيكات شخصية',
    'Cash Payment & Bank Loan': 'دفع نقدي وقرض بنكي',
    'Weekly': 'أسبوعي', 'Monthly': 'شهري', 'Yearly': 'سنوي',

    'Yes': 'نعم', 'No': 'لا',
  };

  static String translate(BuildContext context, String englishValue) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    if (!isArabic) return englishValue;
    return _arabic[englishValue] ?? englishValue;
  }
}
