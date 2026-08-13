import 'package:damarota_new/features/post/model/post_model.dart';

class PlatePost {
  User? user;
  bool? isLikes;
  bool? isSave;
  bool? isFollowe;
  String? imageCarMake;
  Plate_info? post;
  bool? isVerified;

  PlatePost({
    this.user,
    this.isLikes,
    this.isSave,
    this.isFollowe,
    this.imageCarMake,
    this.post,
    this.isVerified,
  });

  PlatePost.fromJson(Map<String, dynamic> json) {
    user = json['user'] != null ? User.fromJson(json['user']) : null;
    isLikes = json['isLikes'];
    isSave = json['isSave'];
    isFollowe = json['isFollowe'];
    imageCarMake = json['imageCarMake'];
    post = json['post'] != null ? Plate_info.fromJson(json['post']) : null;
    isVerified = json['isVerified'] == true;
  }

  /// From API GetAllPosts result item (supports camelCase and PascalCase).
  factory PlatePost.fromApiMap(Map<String, dynamic> json) {
    final userMap = json['user'] ?? json['User'];
    final postMap = json['post'] ?? json['Post'];
    return PlatePost(
      user: userMap != null && userMap is Map<String, dynamic>
          ? User.fromJson(Map<String, dynamic>.from(userMap))
          : null,
      isLikes: json['isLikes'] ?? json['IsLikes'],
      isSave: json['isSave'] ?? json['IsSave'],
      isFollowe: json['isFollowe'] ?? json['IsFollowe'],
      imageCarMake: json['imageCarMake'] ?? json['ImageCarMake']?.toString(),
      post: postMap != null && postMap is Map<String, dynamic>
          ? Plate_info.fromApiMap(Map<String, dynamic>.from(postMap))
          : null,
      isVerified: json['isVerified'] == true || json['IsVerified'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (this.user != null) {
      data['user'] = this.user!.toJson();
    }
    data['isLikes'] = this.isLikes;
    data['isSave'] = this.isSave;
    data['isFollowe'] = this.isFollowe;
    data['imageCarMake'] = this.imageCarMake;
    data['isVerified'] = isVerified;
    if (this.post != null) {
      data['post'] = this.post!.toJson();
    }
    return data;
  }
}

class Plate_info {
  int? id;
  List<String>? images;

  /// Plate category: e.g. "|", "||", "|||", "||||", "|||||"
  String? plateCategory;

  /// Plate city
  String? plateCity;

  /// Plate code
  String? plateCode;

  /// Plate number
  String? plateNumber;

  /// Selling price (null if [isPriceAskUs] is true)
  double? sellingPrice;

  /// When true, show "Ask Us" instead of price
  bool? isPriceAskUs;

  /// true = Negotiation For Price, false = Not Negotiation For Price
  bool? priceNegotiation;

  /// Counts from API (PlatPostsMapDTO)
  int? likeCount;
  int? saveCount;
  int? countShare;
  int? countCall;
  int? countWhatsApp;
  int? countBeep;

  Plate_info({
    this.id,
    this.images,
    this.plateCategory,
    this.plateCity,
    this.plateCode,
    this.plateNumber,
    this.sellingPrice,
    this.isPriceAskUs,
    this.priceNegotiation,
    this.likeCount,
    this.saveCount,
    this.countShare,
    this.countCall,
    this.countWhatsApp,
    this.countBeep,
  });

  Plate_info.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    images = json['images']?.cast<String>();
    plateCategory = json['plateCategory'];
    plateCity = json['plateCity'];
    plateCode = json['plateCode'];
    plateNumber = json['plateNumber'];
    sellingPrice = json['sellingPrice'] != null
        ? (json['sellingPrice'] as num).toDouble()
        : null;
    isPriceAskUs = json['isPriceAskUs'];
    priceNegotiation = json['priceNegotiation'];
  }

  /// From API PlatPostsMapDTO (camelCase or PascalCase).
  factory Plate_info.fromApiMap(Map<String, dynamic> json) {
    dynamic v(dynamic k) => json[k] ?? (k is String && k.isNotEmpty ? json[k[0].toUpperCase() + k.substring(1)] : null);
    final idVal = v('id');
    final sellingPriceVal = v('sellingPriceNumber') ?? v('sellingPrice');
    final askingVal = v('asking');
    final priceNeg = v('priceNegotiation');
    int numVal(String key) {
      final x = v(key);
      if (x == null) return 0;
      if (x is int) return x;
      return int.tryParse(x.toString()) ?? 0;
    }
    return Plate_info(
      id: idVal != null ? (idVal is int ? idVal : int.tryParse(idVal.toString())) : null,
      images: (json['images'] ?? json['Images'])?.cast<String>(),
      plateCategory: (v('numberType') ?? v('plateCategory'))?.toString(),
      plateCity: v('plateCity')?.toString(),
      plateCode: v('plateCode')?.toString(),
      plateNumber: v('plateNumber')?.toString(),
      sellingPrice: sellingPriceVal != null ? (sellingPriceVal is num ? sellingPriceVal.toDouble() : double.tryParse(sellingPriceVal.toString())) : null,
      isPriceAskUs: askingVal != null && askingVal != false,
      priceNegotiation: priceNeg == true,
      likeCount: numVal('likeCount'),
      saveCount: numVal('saveCount'),
      countShare: numVal('countShare'),
      countCall: numVal('countCall'),
      countWhatsApp: numVal('countWhatsApp'),
      countBeep: numVal('countBeep'),
    );
  }
//businessZone
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['images'] = images;
    data['plateCategory'] = plateCategory;
    data['plateCity'] = plateCity;
    data['plateCode'] = plateCode;
    data['plateNumber'] = plateNumber;
    data['sellingPrice'] = sellingPrice;
    data['isPriceAskUs'] = isPriceAskUs;
    data['priceNegotiation'] = priceNegotiation;
    data['likeCount'] = likeCount;
    data['saveCount'] = saveCount;
    data['countShare'] = countShare;
    data['countCall'] = countCall;
    data['countWhatsApp'] = countWhatsApp;
    data['countBeep'] = countBeep;
    return data;
  }
}

//Damarota@123 // pp.qqq@damarota.com
/// Demo data for plate numbers screen (development / UI preview).
List<PlatePost> get demoPlatePosts {
  final user1 = User(
    id: '1',
    firstName: 'Ahmed',
    lastName: 'Mohamed',
    firstNameArabic: 'أحمد',
    lastNameArabic: 'محمد',
    userName: 'ahmed_m',
    imageLogo:
        'StaticFile/Images/36c22536-993b-41b2-b9b2-1ee056ed0824_IMG-20250930-WA0036.jpg',
    city: 'Riyadh',
    usersType: 'Personal',
    businessGate: 'Business',
    businessZone: 'Zone 1',
    businessActivity: 'Activity 1',
    otherBusinessActivity: 'Other Activity 1',
    latitude: '1.1111111111111111',
    longitude: '1.1111111111111111',
    age: '20',
    gender: 'Male',
    nationality: 'Saudi',
    subscriberType: 'Personal',
    businessCity: 'Riyadh',
  );
  final user2 = User(
    id: '2',
    firstName: 'Sara',
    lastName: 'Ali',
    firstNameArabic: 'سارة',
    lastNameArabic: 'علي',
    userName: 'sara_a',
    imageLogo:
        'StaticFile/Images/36c22536-993b-41b2-b9b2-1ee056ed0824_IMG-20250930-WA0036.jpg',
    city: 'Jeddah',
    usersType: 'Personal',
    businessGate: 'Business',
    businessZone: 'Zone 1',
    businessActivity: 'Activity 1',
    otherBusinessActivity: 'Other Activity 1',
    latitude: '1.1111111111111111',
    longitude: '1.1111111111111111',
    age: '20',
    gender: 'Male',
    nationality: 'Saudi',
    subscriberType: 'Personal',
    businessCity: 'Riyadh',
  );
  final user3 = User(
    id: '3',
    firstName: 'Khaled',
    lastName: 'Omar',
    firstNameArabic: 'خالد',
    lastNameArabic: 'عمر',
    userName: 'khaled_o',
    imageLogo:
        'StaticFile/Images/36c22536-993b-41b2-b9b2-1ee056ed0824_IMG-20250930-WA0036.jpg',
    city: 'Dammam',
    usersType: 'Personal',
    businessGate: 'Business',
    businessZone: 'Zone 1',
    businessActivity: 'Activity 1',
    otherBusinessActivity: 'Other Activity 1',
    latitude: '1.1111111111111111',
    longitude: '1.1111111111111111',
    age: '20',
    gender: 'Male',
    nationality: 'Saudi',
    subscriberType: 'Personal',
    businessCity: 'Riyadh',
  );

  return [
    PlatePost(
      user: user1,
      post: Plate_info(
        id: 1,
        images: [
          'https://picsum.photos/seed/plate1/400/300',
        ],
        plateCategory: '|',
        plateCity: 'Riyadh',
        plateCode: 'A',
        plateNumber: '1234',
        sellingPrice: 50000,
        isPriceAskUs: false,
        priceNegotiation: true,
      ),
      isLikes: false,
      isSave: false,
      isFollowe: false,
      isVerified: false,
    ),
    PlatePost(
      user: user2,
      post: Plate_info(
        id: 2,
        images: [
          'https://picsum.photos/seed/plate2/400/300',
        ],
        plateCategory: '||',
        plateCity: 'Jeddah',
        plateCode: 'B',
        plateNumber: '5678',
        sellingPrice: null,
        isPriceAskUs: true,
        priceNegotiation: false,
      ),
      isLikes: false,
      isSave: false,
      isFollowe: false,
      isVerified: false,
    ),
    PlatePost(
      user: user3,
      post: Plate_info(
        id: 3,
        images: [
          'https://picsum.photos/seed/plate3/400/300',
        ],
        plateCategory: '|||||',
        plateCity: 'Dammam',
        plateCode: 'C',
        plateNumber: '9999',
        sellingPrice: 120000,
        isPriceAskUs: false,
        priceNegotiation: true,
      ),
      isLikes: false,
      isSave: false,
      isFollowe: false,
      isVerified: false,
    ),
  ];
}
