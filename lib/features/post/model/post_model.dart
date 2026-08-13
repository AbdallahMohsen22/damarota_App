class ListPost {
  List<Post>? result;

  ListPost({this.result});

  ListPost.fromJson(Map<String, dynamic> json) {
    if (json['result'] != null) {
      result = <Post>[];
      json['result'].forEach((v) {
        result!.add(Post.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (this.result != null) {
      data['result'] = this.result!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Post {
  User? user;
  bool? isLikes;
  bool? isSave;
  bool? isFollowe;
  String? imageCarMake;
  Post_info? post;
  bool? isVerified;

  Post({
    this.user,
    this.isLikes,
    this.isSave,
    this.isFollowe,
    this.imageCarMake,
    this.post,
    this.isVerified,
  });

  Post.fromJson(Map<String, dynamic> json) {
    user = json['user'] != null ? User.fromJson(json['user']) : null;
    isLikes = json['isLikes'];
    isSave = json['isSave'];
    isFollowe = json['isFollowe'];
    imageCarMake = json['imageCarMake'];
    post = json['post'] != null ? Post_info.fromJson(json['post']) : null;
    isVerified = json['isVerified'] == true || json['isVerfied'] == true;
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

class User {
  String? firstName;
  String? lastName;
  String? firstNameArabic;
  String? lastNameArabic;
  String? id;
  String? userName;
  String? imageLogo;
  String? age;
  String? gender;
  String? nationality;
  String? city;
  String? subscriberType;
  String? businessCity;
  String? businessActivity;
  String? otherBusinessActivity;
  String? latitude;
  String? longitude;
  String? usersType;
  String? businessGate;
  String? businessZone;
  bool? isVerifiedSeller;
  bool? isVerified;

  User({
    this.firstName,
    this.lastName,
    this.firstNameArabic,
    this.lastNameArabic,
    this.id,
    this.userName,
    this.imageLogo,
    this.age,
    this.gender,
    this.nationality,
    this.city,
    this.subscriberType,
    this.businessCity,
    this.businessActivity,
    this.otherBusinessActivity,
    this.latitude,
    this.longitude,
    this.usersType,
    this.businessGate,
    this.businessZone,
    this.isVerifiedSeller,
    this.isVerified,
  });

  User.fromJson(Map<String, dynamic> json) {
    firstName = json['firstName'];
    lastName = json['lastName'];
    firstNameArabic = json['firstNameArabic'];
    lastNameArabic = json['lastNameArabic'];
    id = json['id'];
    userName = json['userName'];
    imageLogo = json['imageLogo'];
    age = json['age']?.toString();
    gender = json['gender'];
    nationality = json['nationality'];
    city = json['city'];
    subscriberType = json['subscriberType'];
    businessCity = json['businessCity'];
    businessActivity = json['businessActivity'];
    otherBusinessActivity = json['otherBusinessActivity'];
    latitude = json['latitude']?.toString();
    longitude = json['longitude']?.toString();
    usersType = json['usersType'];
    businessGate = json['businessGate'];
    businessZone = json['businessZone'];
    isVerifiedSeller = json['isVerifiedSeller'] == true;
    isVerified = json['isVerified'] == true || json['isVerfied'] == true;
    if (json['businessZone'] != null || json['BusinessZone'] != null) {
      print(
        '✅ businessZone found: ${json['businessZone'] ?? json['BusinessZone']}',
      );
    } else {
      print('❌ businessZone is NULL. Available keys: ${json.keys.toList()}');
    }
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['firstName'] = this.firstName;
    data['lastName'] = this.lastName;
    data['firstNameArabic'] = this.firstNameArabic;
    data['lastNameArabic'] = this.lastNameArabic;
    data['id'] = this.id;
    data['userName'] = this.userName;
    data['imageLogo'] = this.imageLogo;
    data['age'] = this.age;
    data['gender'] = this.gender;
    data['nationality'] = this.nationality;
    data['city'] = this.city;
    data['subscriberType'] = this.subscriberType;
    data['businessCity'] = this.businessCity;
    data['businessActivity'] = this.businessActivity;
    data['otherBusinessActivity'] = this.otherBusinessActivity;
    data['latitude'] = this.latitude;
    data['longitude'] = this.longitude;
    data['usersType'] = this.usersType;
    data['businessGate'] = this.businessGate;
    data['businessZone'] = this.businessZone;
    data['isVerifiedSeller'] = this.isVerifiedSeller;
    data['isVerified'] = this.isVerified;
    return data;
  }
}

class Post_info {
  int? id;
  List<String>? images;
  String? carMake;
  String? carModel;
  String? carTrim;
  double? modelYear;
  String? fuel;
  String? transmission;
  String? driveSystem;
  String? litters;
  String? cylinder;
  String? engineAspirated;
  String? millageKm;
  double? millageMill;
  String? carmakeOrigin;
  String? regionalSpecs;
  String? bodyCategory;
  String? specsTrim;
  String? intColor;
  String? extColor;
  String? doors;
  String? steeringSide;
  String? seats;
  String? sunRoof;
  String? conversionBody;
  String? motorWord;
  String? mobile;
  String? whatsapp;
  String? location;
  String? warranty;

  String? report;
  bool? sold;
  int? likeCount;
  int? saveCount;

  String? createdAt;
  int? countShare;
  int? countCall;
  int? countWhatsApp;
  int? countView;
  bool? feature;
  bool? refresh;
  int? countBeep;
  String? businessGate;
  String? conditionMotor;
  bool? isExport;
  List<String>? exportTo;
  Damage? damage;
  UsedAndNew? usedAndNew;
  AuctionUsed? auctionUsed;
  int? mainCategoryId;
  int? subCategoryId;
  double? priceForExport;
  bool? isRent;
  List<String>? rentType;
  bool? isDamage;
  String? lossType;
  String? sale;
  String? keys;
  String? start;

  // ✅ NEW: these ship as flat fields on `post` in the real API response
  // (damage/damage-related endpoints always return `damage: null`), so
  // they must be parsed here directly rather than relying on the nested
  // Damage object, which is dead data on every real payload observed.
  List<String>? primaryDamage;
  List<String>? secondaryDamage;

  Post_info({
    this.id,
    this.images,
    this.carMake,
    this.carModel,
    this.carTrim,
    this.modelYear,
    this.fuel,
    this.transmission,
    this.driveSystem,
    this.litters,
    this.cylinder,
    this.engineAspirated,
    this.carmakeOrigin,
    this.regionalSpecs,
    this.bodyCategory,
    this.steeringSide,
    this.doors,
    this.specsTrim,
    this.seats,
    this.sunRoof,
    this.conversionBody,
    this.mobile,
    this.whatsapp,
    this.intColor,
    this.extColor,
    this.millageKm,
    this.millageMill,
    this.motorWord,
    this.location,
    this.report,
    this.sold,
    this.likeCount,
    this.saveCount,
    this.createdAt,
    this.countShare,
    this.countCall,
    this.countWhatsApp,
    this.countView,
    this.feature,
    this.refresh,
    this.countBeep,
    this.businessGate,
    this.conditionMotor,
    this.isExport,
    this.exportTo,
    this.damage,
    this.usedAndNew,
    this.auctionUsed,
    this.subCategoryId,
    this.mainCategoryId,
    this.priceForExport,
    this.isRent,
    this.rentType,
    this.isDamage,
    this.lossType,
    this.sale,
    this.keys,
    this.start,
    this.warranty,
    this.primaryDamage,
    this.secondaryDamage,
  });

  Post_info.fromJson(Map<String, dynamic> json) {
    mainCategoryId = json['mainCategoryId'];
    subCategoryId = json['subCategoryId'];
    id = json['id'];
    final rawImages = json['images'] ?? json['Images'];
    images = (rawImages as List?)
        ?.where((e) => e != null)
        .map((e) => e.toString())
        .toList();
    carMake = json['carMake']?.toString();
    carModel = json['carModel']?.toString();
    carTrim = json['carTrim']?.toString();

    modelYear = json['modelYear'] != null
        ? (json['modelYear'] as num).toDouble()
        : null;

    fuel = json['fuel']?.toString();
    transmission = json['transmission']?.toString();
    driveSystem = json['driveSystem']?.toString();
    litters = json['litters']?.toString();
    cylinder = json['cylinder']?.toString();
    engineAspirated = json['engineAspirated']?.toString();
    carmakeOrigin = json['carmakeOrigin']?.toString();
    regionalSpecs = json['regionalSpecs']?.toString();
    bodyCategory = json['bodyCategory']?.toString();
    steeringSide = json['steeringSide']?.toString();
    doors = json['doors']?.toString();
    specsTrim = json['specsTrim']?.toString();
    seats = json['seats']?.toString();
    sunRoof = json['sunRoof']?.toString();
    conversionBody = json['conversionBody']?.toString();
    mobile = json['mobile']?.toString();
    whatsapp = json['whatsapp']?.toString();
    intColor = json['intColor']?.toString();
    extColor = json['extColor']?.toString();
    millageKm = json['millageKm']?.toString();

    millageMill = json['millageMill'] != null
        ? (json['millageMill'] as num).toDouble()
        : null;

    motorWord = json['motorWord']?.toString();
    location = json['location']?.toString();
    report = json['report']?.toString();
    sold = json['sold'];
    likeCount = json['likeCount'];
    saveCount = json['saveCount'];
    createdAt = json['createdAt']?.toString();
    countShare = json['countShare'];
    countCall = json['countCall'];
    countWhatsApp = json['countWhatsApp'];
    countView = json['countView'];
    feature = json['feature'];
    refresh = json['refresh'];
    countBeep = json['countBeep'];
    businessGate = json['businessGate']?.toString();
    conditionMotor = json['conditionMotor']?.toString();
    isExport = json['isExport'];

    final rawExportTo = json['exportTo'] ?? json['ExportTo'];
    exportTo = (rawExportTo as List?)
        ?.where((e) => e != null)
        .map((e) => e.toString())
        .toList();

    damage = (json['damage'] ?? json['Damage']) != null
        ? Damage.fromJson(json['damage'] ?? json['Damage'])
        : null;
    usedAndNew = (json['usedAndNew'] ?? json['UsedAndNew']) != null
        ? UsedAndNew.fromJson(json['usedAndNew'] ?? json['UsedAndNew'])
        : null;
    auctionUsed = (json['auctionUsed'] ?? json['AuctionUsed']) != null
        ? AuctionUsed.fromJson(json['auctionUsed'] ?? json['AuctionUsed'])
        : null;

    priceForExport = (json['priceForExport'] ?? json['PriceForExport']) != null
        ? ((json['priceForExport'] ?? json['PriceForExport']) as num).toDouble()
        : null;

    isRent = json['isRent'] ?? json['IsRent'];
    final rawRentType = json['rentType'] ?? json['RentType'];
    rentType = (rawRentType as List?)
        ?.where((e) => e != null)
        .map((e) => e.toString())
        .toList();
    isDamage = json['isDamage'] ?? json['IsDamage'];
    lossType = (json['lossType'] ?? json['LossType'])?.toString();
    sale = (json['sale'] ?? json['Sale'])?.toString();
    keys = (json['keys'] ?? json['Keys'])?.toString();
    start = (json['start'] ?? json['Start'])?.toString();
    warranty = (json['warranty'] ?? json['Warranty'])?.toString();

    final rawPrimaryDamage = json['primaryDamage'] ?? json['PrimaryDamage'];
    primaryDamage = (rawPrimaryDamage as List?)
        ?.where((e) => e != null)
        .map((e) => e.toString())
        .where((e) => e.toLowerCase() != 'null')
        .toList();

    final rawSecondaryDamage =
        json['secondaryDamage'] ?? json['SecondaryDamage'];
    secondaryDamage = (rawSecondaryDamage as List?)
        ?.where((e) => e != null)
        .map((e) => e.toString())
        .where((e) => e.toLowerCase() != 'null')
        .toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['mainCategoryId'] = this.mainCategoryId;
    data['subCategoryId'] = this.subCategoryId;
    data['id'] = this.id;
    data['images'] = this.images;
    data['carMake'] = this.carMake;
    data['carModel'] = this.carModel;
    data['carTrim'] = this.carTrim;
    data['modelYear'] = this.modelYear;
    data['fuel'] = this.fuel;
    data['transmission'] = this.transmission;
    data['driveSystem'] = this.driveSystem;
    data['litters'] = this.litters;
    data['cylinder'] = this.cylinder;
    data['engineAspirated'] = this.engineAspirated;
    data['carmakeOrigin'] = this.carmakeOrigin;
    data['regionalSpecs'] = this.regionalSpecs;
    data['bodyCategory'] = this.bodyCategory;
    data['steeringSide'] = this.steeringSide;
    data['doors'] = this.doors;
    data['specsTrim'] = this.specsTrim;
    data['seats'] = this.seats;
    data['sunRoof'] = this.sunRoof;
    data['conversionBody'] = this.conversionBody;
    data['mobile'] = this.mobile;
    data['whatsapp'] = this.whatsapp;
    data['intColor'] = this.intColor;
    data['extColor'] = this.extColor;
    data['millageKm'] = this.millageKm;
    data['millageMill'] = this.millageMill;
    data['motorWord'] = this.motorWord;
    data['location'] = this.location;
    data['report'] = this.report;
    data['sold'] = this.sold;
    data['likeCount'] = this.likeCount;
    data['saveCount'] = this.saveCount;
    data['createdAt'] = this.createdAt;
    data['countShare'] = this.countShare;
    data['countCall'] = this.countCall;
    data['countWhatsApp'] = this.countWhatsApp;
    data['countView'] = this.countView;
    data['feature'] = this.feature;
    data['refresh'] = this.refresh;
    data['countBeep'] = this.countBeep;
    data['businessGate'] = this.businessGate;
    data['conditionMotor'] = this.conditionMotor;
    data['isExport'] = this.isExport;
    data['exportTo'] = this.exportTo;
    data['priceForExport'] = this.priceForExport;
    data['isRent'] = isRent;
    data['rentType'] = this.rentType;
    data['isDamage'] = isDamage;
    data['warranty'] = this.warranty;
    data['lossType'] = this.lossType;
    data['sale'] = this.sale;
    data['keys'] = this.keys;
    data['start'] = this.start;
    data['primaryDamage'] = this.primaryDamage;
    data['secondaryDamage'] = this.secondaryDamage;

    if (this.damage != null) {
      data['damage'] = this.damage!.toJson();
    }
    if (this.usedAndNew != null) {
      data['usedAndNew'] = this.usedAndNew!.toJson();
    }
    if (this.auctionUsed != null) {
      data['auctionUsed'] = this.auctionUsed!.toJson();
    }
    return data;
  }
}

class Damage {
  List<String>? primaryDamage; // Now a list of strings
  List<String>? secondaryDamage; // Now a list of strings
  String? lossType;
  String? sale;
  String? keys;
  String? start;
  String? currentBid;
  String? asking;
  double? typingNumder;
  String? warranty;

  Damage({
    this.primaryDamage,
    this.secondaryDamage,
    this.lossType,
    this.sale,
    this.keys,
    this.start,
    this.currentBid,
    this.asking,
    this.typingNumder,
    this.warranty,
  });

  Damage.fromJson(Map<String, dynamic> json) {
    final rawPrimary = json['primaryDamage'] ?? json['PrimaryDamage'];
    primaryDamage = (rawPrimary as List?)
        ?.where((e) => e != null)
        .map((e) => e.toString())
        .toList();
    final rawSecondary = json['secondaryDamage'] ?? json['SecondaryDamage'];
    secondaryDamage = (rawSecondary as List?)
        ?.where((e) => e != null)
        .map((e) => e.toString())
        .toList();
    lossType = (json['lossType'] ?? json['LossType'])
        ?.toString(); // ✅ Convert to String
    sale = (json['sale'] ?? json['Sale'])?.toString(); // ✅ Convert to String
    keys = (json['keys'] ?? json['Keys'])?.toString(); // ✅ Convert to String
    start = (json['start'] ?? json['Start'])?.toString(); // ✅ Convert to String
    currentBid = (json['currentBid'] ?? json['CurrentBid'])?.toString();
    asking = (json['asking'] ?? json['Asking'])
        ?.toString(); // ✅ Convert to String
    typingNumder = json['typingNumder'] != null
        ? (json['typingNumder'] as num).toDouble()
        : (json['TypingNumder'] != null
              ? (json['TypingNumder'] as num).toDouble()
              : null);
    warranty = (json['warranty'] ?? json['Warranty'])
        ?.toString(); // ✅ Convert to String
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['primaryDamage'] = this.primaryDamage;
    data['secondaryDamage'] = this.secondaryDamage;
    data['lossType'] = this.lossType;
    data['sale'] = this.sale;
    data['keys'] = this.keys;
    data['start'] = this.start;
    data['currentBid'] = this.currentBid;
    data['asking'] = this.asking;
    data['typingNumder'] = this.typingNumder;
    return data;
  }
}

class UsedAndNew {
  String? warranty; // Warranty information
  String? sellingUAEOnly; // Whether the vehicle is only for sale in UAE
  String? paymentMethod; // Payment method for the vehicle
  String? sellingPriceasking; // Asking selling price in text
  double? sellingPriceNumber; // Asking selling price as a number
  String? monthlyPriceasking; // Asking monthly price in text
  double? monthlyPriceNumder; // Asking monthly price as a number

  UsedAndNew({
    this.warranty,
    this.sellingUAEOnly,
    this.paymentMethod,
    this.sellingPriceasking,
    this.sellingPriceNumber,
    this.monthlyPriceasking,
    this.monthlyPriceNumder,
  });

  UsedAndNew.fromJson(Map<String, dynamic> json) {
    warranty = (json['warranty'] ?? json['Warranty'])
        ?.toString(); // ✅ Convert to String
    sellingUAEOnly = (json['sellingUAEOnly'] ?? json['SellingUAEOnly'])
        ?.toString(); // ✅ Convert to String
    paymentMethod = (json['paymentMethod'] ?? json['PaymentMethod'])
        ?.toString(); // ✅ Convert to String
    sellingPriceasking =
        (json['sellingPriceasking'] ?? json['SellingPriceasking'])
            ?.toString(); // ✅ Convert to String
    sellingPriceNumber =
        (json['sellingPriceNumber'] ?? json['SellingPriceNumber']) != null
        ? ((json['sellingPriceNumber'] ?? json['sellingPriceNumber']) as num)
              .toDouble()
        : null;
    monthlyPriceasking =
        (json['monthlyPriceasking'] ?? json['MonthlyPriceasking'])
            ?.toString(); // ✅ Convert to String
    monthlyPriceNumder =
        (json['monthlyPriceNumder'] ?? json['MonthlyPriceNumder']) != null
        ? ((json['monthlyPriceNumder'] ?? json['MonthlyPriceNumder']) as num)
              .toDouble()
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['warranty'] = this.warranty;
    data['sellingUAEOnly'] = this.sellingUAEOnly;
    data['paymentMethod'] = this.paymentMethod;
    data['sellingPriceasking'] = this.sellingPriceasking;
    data['sellingPriceNumber'] = this.sellingPriceNumber;
    data['monthlyPriceasking'] = this.monthlyPriceasking;
    data['monthlyPriceNumder'] = this.monthlyPriceNumder;
    return data;
  }
}

class AuctionUsed {
  String? sale; // Sale information
  String? keys; // Keys information
  String? start; // Start information

  AuctionUsed({this.sale, this.keys, this.start});

  // Constructor to create an instance from a JSON map
  AuctionUsed.fromJson(Map<String, dynamic> json) {
    sale = (json['sale'] ?? json['Sale'])?.toString(); // ✅ Add .toString()
    keys = (json['keys'] ?? json['Keys'])?.toString(); // ✅ Add .toString()
    start = (json['start'] ?? json['Start'])?.toString(); // ✅ Add .toString()
  }
  // Convert the object to a JSON map
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['sale'] = sale;
    data['keys'] = keys;
    data['start'] = start;
    return data;
  }
}
