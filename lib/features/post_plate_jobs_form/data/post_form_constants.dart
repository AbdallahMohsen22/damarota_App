/// Single source of truth for ALL dropdown lists used in Add/Edit Post forms.
/// This eliminates inconsistencies between AddPostCubit and EditPostCubit.
class PostFormConstants {
  PostFormConstants._();

  // ─────────────────── Brand Information ───────────────────

  static const List<String> modelYearList = [
    '2027',
    '2026',
    '2025',
    '2024',
    '2023',
    '2022',
    '2021',
    '2020',
    '2019',
    '2018',
    '2017',
    '2016',
    '2015',
    '2014',
    '2013',
    '2012',
    '2011',
    '2010',
    '2009',
    '2008',
    '2007',
    '2006',
    '2005',
    '2004',
    '2003',
    '2002',
    '2001',
    '2000',
    '1999',
    '1998',
    '1997',
    '1996',
    '1995',
  ];

  // ─────────────────── Technical Information ───────────────────

  static const List<String> fuelList = [
    'Petrol',
    'Diesel',
    'Hybrid',
    'Electric',
  ];

  static const List<String> transmissionList = ['AT', 'MT'];

  static const List<String> driveSystemList = [
    'FWD',
    'RWD',
    'AWD',
    '2WD',
    '4WD',
  ];

  static const List<String> cylinderList = [
    // 'None',
    'V2',
    'V3',
    'V4',
    'V5',
    'V6',
    'V7',
    'V8',
    'V9',
    'V11',
    'V12',
    'V13',
    'V14',
  ];

  static const List<String> engineAspiratedList = [
    'Hybrid',
    'Turbo',
    'Twin-Turbo',
    'Turbocharged',
    'Supercharged',
    'Naturally',
  ];

  static const List<String> kilometresList = ['Kms', 'Mile'];

  static const List<String> zeroTypingList = ['Zero', 'Typing'];

  static const List<String> carConditionList = ['New', 'Used', 'Damage'];

  static const List<String> carConditionListAuction = ['Used', 'Damage'];

  // ─────────────────── Specification Information ───────────────────

  static const List<String> carMakeOriginList = [
    'China',
    'England',
    'France',
    'Germany',
    'India',
    'Iran',
    'Italy',
    'Japan',
    'Korea',
    'Malaysia',
    'Netherlands',
    'Russia',
    'Spain',
    'Sweden',
    'UAE',
    'USA',
  ];

  static const List<String> regionalSpecsList = [
    'Middle East',
    'North America',
    'Europe',
    'Asia',
    'Africa',
    'Australia',
    'Latin America',
    'GCC',
    'American',
    'Canadian',
    'European',
    'Japanese',
    'Korean',
    'Chinese',
  ];

  static const List<String> motorWorldList = [
    'High performance Motors',
    'Old Motors',
    'Light and Medium Motors',
    'Commercial Motors',
    'Special Motors',
    'Modified & Custom Motors',
    'Powersports Motors',
    'Recreation Motors',
    'Heavy Motors',
    // 'Custom Motors',
  ];

  static const List<String> bodyTypeList = [
    'Grand Tourer',
    'Super Sport',
    'Classic Cars',
    'Micro',
    'Hatch',
    'Cuv',
    'Mpv',
    'Suv',
    'Pick',
    'Coupe',
    'Convertible',
    'Sedan',
    'Station',
    'Limousine',
    'Minivan',
    'Van',
    'Caravan',
    'Minibus',
    'Bus',
    'Ambulance',
    'Special Purpose',
    'Modified Cars',
  ];

  static const List<String> specsTrimList = [
    'Full',
    'Mid',
    'Basic',
    'Edition',
    'Special',
    'Vip',
    'Business',
    'Limited',
    'BlackEdition',
  ];

  static const List<String> intColorList = [
    'Black',
    'White',
    'Gray',
    'Blue',
    'Silver',
    'Red',
    'Gold',
    'Burgundy',
    'Green',
    'Brown',
    'Orange',
    'Yellow',
    'Bronze',
    'Pink',
    'Beige',
    'Teal',
    'Maroon',
    'Purple',
    'Tan',
    'Other Color',
  ];

  static const List<String> extColorList = [
    'Black',
    'White',
    'Gray',
    'Blue',
    'Silver',
    'Red',
    'Gold',
    'Burgundy',
    'Green',
    'Brown',
    'Orange',
    'Yellow',
    'Bronze',
    'Pink',
    'Beige',
    'Teal',
    'Maroon',
    'Purple',
    'Tan',
    'Other Color',
  ];

  static const List<String> doorsList = ['2', '3', '4', '5+'];

  static const List<String> seatsList = ['2', '4', '5', '6', '7', '8', '8+'];

  static const List<String> steeringSideList = [
    'Left-hand drive',
    'Right-hand drive',
  ];

  static const List<String> sunRoofList = ['SunRoof', 'Panorama', 'No Have'];

  static const List<String> conversationBodyList = [
    'Full Body',
    'Interface',
    'Kit',
    'Front & Back interface',
    'Origin',
  ];

  // ─────────────────── Price Information ───────────────────

  static const List<String> addPriceAskingFilterList = [
    'Asking',
    'Add price',
    'Typing...',
    'Ask us',
  ];

  /// Used for payment method non-cash and current bid: web NON_CASH_PRICE_OPTIONS
  static const List<String> nonCashPriceOptions = ['Ask us', 'Add price'];

  static const List<String> sellingPriceList = ['Asking', 'Typing...'];

  static const List<String> monthlyPriceList = ['Asking', 'Typing...'];

  static const List<String> exportPriceList = ['Asking', 'Typing...'];

  /// Fixed export country list matching web EXPORT_COUNTRY_LIST
  static const List<String> exportCountryList = [
    'Saudi Arabia',
    'Oman',
    'Kuwait',
    'Bahrain',
    'Qatar',
    'Egypt',
    'Jordan',
    'Iraq',
    'Iran',
    'India',
    'Pakistan',
    'UK',
    'USA',
    'Germany',
    'France',
    'Japan',
    'China',
    'Australia',
    'South Africa',
    'Nigeria',
    'Kenya',
    'Other',
  ];

  static const List<String> warrantyList = [
    'UAE Agent Warranty',
    'Certified Warranty',
    'Seller Warranty Until Registration',
    'Seller Warranty Until Delivery',
  ];

  static const List<String> sellingCountryList = [
    'Selling In UAE only',
    'Selling To Export only',
    'UAE & Export Selling',
  ];

  static const List<String> paymentMethodList = [
    'Cash Payment',
    'Bank Loan',
    'Personal Cheques',
    'Cash Payment & Bank Loan',
  ];

  static const List<String> rentTypeList = ['Weekly', 'Monthly', 'Yearly'];

  static const List<String> locationList = [
    'Dubai',
    'Sharjah',
    'Ajman',
    'RAK',
    'Fujairah',
    'Abu Dhabi',
    'UAQ',
    'Al Ain',
  ];

  // ─────────────────── Damage Information ───────────────────

  static const List<String> primaryDamageList = [
    'None',
    'All',
    'Front',
    'Front Right',
    'Front Left',
    'Rear',
    'Rear Right',
    'Rear Left',
    'Right side',
    'Left Side',
    'Roof',
  ];

  static const List<String> secondaryDamageList = [
    'None',
    'All',
    'Chassis',
    'Gearbox',
    'Engine',
    'Suspension',
    'Mechanical',
    'Electrical',
    'Interior',
    'Body',
    'Doors',
    'Steering',
    'Dashboard',
  ];

  static const List<String> lossTypeList = [
    'None',
    'Drowned',
    'Burned',
    'Stored',
    'Accident',
    'Violations',
  ];

  static const List<String> yesNoList = ['Yes', 'No'];

  // ─────────────────── Motor World to Body Type Mapping ───────────────────

  static const Map<String, List<String>> motorWorldToBodyType = {
    'High performance Motors': ['Super Sport', 'Grand Tourer'],
    'Old Motors': ['Classic Cars'],
    'Light and Medium Motors': [
      'Micro',
      'Hatch',
      'Cuv',
      'Mpv',
      'Suv',
      'Pick',
      'Coupe',
      'Convertible',
      'Sedan',
      'Station',
      'Limousine',
    ],
    'Commercial Motors': [
      'Minivan',
      'Van',
      'Caravan',
      'Minibus',
      'Bus',
      'Ambulance',
    ],
    'Special Motors': [
      'Special Purpose',
      'Micro',
      'Hatch',
      'Cuv',
      'Mpv',
      'Suv',
      'Pick',
      'Coupe',
      'Convertible',
      'Sedan',
      'Station',
      'Limousine',
      'Super Sport',
      'Grand Tourer',
      'Minivan',
      'Van',
      'Caravan',
      'Minibus',
      'Bus',
    ],
    'Custom Motors': [
      'Modified Cars',
      'Micro',
      'Hatch',
      'Cuv',
      'Mpv',
      'Suv',
      'Pick',
      'Coupe',
      'Convertible',
      'Sedan',
      'Station',
      'Limousine',
      'Minivan',
      'Van',
      'Caravan',
      'Minibus',
      'Bus',
    ],
    'Terrain Motors': ['ATV', '3 Wheels', 'UTV'],
    'Service Motors': ['Jet Water', 'Sigh Seeing', 'Golf Cart'],
    'Heavy Motors': ['Truck', 'Trailer', 'Equipment'],
  };
}
