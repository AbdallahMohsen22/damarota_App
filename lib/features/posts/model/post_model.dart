// class Post {
//   User? user;
//   bool? isLikes;
//   bool? isSave;
//   bool? isFollowe;
//   int? postId;
//   List<String>? images;
//   String? carMake;
//   List<String>? imageCarMake;
//   String? carModel;
//   String? carTrim;
//   String? modelYear;
//   String? fuel;
//   String? transmission;
//   String? driveSystem;
//   String? litters;
//   String? cylinder;
//   String? engineAspirated;
//   String? carmakeOrigin;
//   String? regionalSpecs;
//   String? bodyCategory;
//   String? steeringSide;
//   String? doors;
//   String? specsTrim;
//   String? seats;
//   String? sunRoof;
//   String? conversionBody;
//   String? warranty;
//   String? sellingUAEOnly;
//   String? paymentMethod;
//   String? sellingPriceasking;
//   double? sellingPriceNumber;
//   String? monthlyPriceasking;
//   double? monthlyPriceNumder;
//   String? mobile;
//   String? whatsapp;
//   String? intColor;
//   String? extColor;
//   String? millageKm;
//   double? millageMill;
//   String? motorWord;
//   String? location;
//   String? category1;
//   String? category2;
//   int? report;
//   bool? sold;
//   int? likeCount;
//   int? saveCount;
//   String? createdAt;
//   int? countShare;
//   int? countCall;
//   int? countWhatsApp;
//   int? countView;
//   int? beepCount;
//   bool? feature;
//   bool? refresh;
//
//   Post(
//       {this.user,
//         this.isLikes,
//         this.isSave,
//         this.isFollowe,
//         this.postId,
//         this.images,
//         this.carMake,
//         this.imageCarMake,
//         this.carModel,
//         this.carTrim,
//         this.modelYear,
//         this.fuel,
//         this.transmission,
//         this.driveSystem,
//         this.litters,
//         this.cylinder,
//         this.engineAspirated,
//         this.carmakeOrigin,
//         this.regionalSpecs,
//         this.bodyCategory,
//         this.steeringSide,
//         this.doors,
//         this.specsTrim,
//         this.seats,
//         this.sunRoof,
//         this.conversionBody,
//         this.warranty,
//         this.sellingUAEOnly,
//         this.paymentMethod,
//         this.sellingPriceasking,
//         this.sellingPriceNumber,
//         this.monthlyPriceasking,
//         this.monthlyPriceNumder,
//         this.mobile,
//         this.whatsapp,
//         this.intColor,
//         this.extColor,
//         this.millageKm,
//         this.millageMill,
//         this.motorWord,
//         this.location,
//         this.category1,
//         this.category2,
//         this.report,
//         this.sold,
//         this.likeCount,
//         this.saveCount,
//         this.createdAt,
//         this.countShare,
//         this.countCall,
//         this.countWhatsApp,
//         this.countView,
//         this.beepCount,
//         this.feature,
//         this.refresh});
//
//   Post.fromJson(Map<String, dynamic> json) {
//     user = json['user'] != null ? new User.fromJson(json['user']) : null;
//     isLikes = json['isLikes'];
//     isSave = json['isSave'];
//     isFollowe = json['isFollowe'];
//     postId = json['postId'];
//     images = json['images'].cast<String>();
//     carMake = json['carMake'];
//     imageCarMake = json['imageCarMake'].cast<String>();
//     carModel = json['carModel'];
//     carTrim = json['carTrim'];
//     modelYear = json['modelYear'];
//     fuel = json['fuel'];
//     transmission = json['transmission'];
//     driveSystem = json['driveSystem'];
//     litters = json['litters'];
//     cylinder = json['cylinder'];
//     engineAspirated = json['engineAspirated'];
//     carmakeOrigin = json['carmakeOrigin'];
//     regionalSpecs = json['regionalSpecs'];
//     bodyCategory = json['bodyCategory'];
//     steeringSide = json['steeringSide'];
//     doors = json['doors'];
//     specsTrim = json['specsTrim'];
//     seats = json['seats'];
//     sunRoof = json['sunRoof'];
//     conversionBody = json['conversionBody'];
//     warranty = json['warranty'];
//     sellingUAEOnly = json['sellingUAEOnly'];
//     paymentMethod = json['paymentMethod'];
//     sellingPriceasking = json['sellingPriceasking'];
//     sellingPriceNumber = json['sellingPriceNumber'];
//     monthlyPriceasking = json['monthlyPriceasking'];
//     monthlyPriceNumder = json['monthlyPriceNumder'];
//     mobile = json['mobile'];
//     whatsapp = json['whatsapp'];
//     intColor = json['intColor'];
//     extColor = json['extColor'];
//     millageKm = json['millageKm'];
//     millageMill = json['millageMill'];
//     motorWord = json['motorWord'];
//     location = json['location'];
//     category1 = json['category1'];
//     category2 = json['category2'];
//     report = json['report'];
//     sold = json['sold'];
//     likeCount = json['likeCount'];
//     saveCount = json['saveCount'];
//     createdAt = json['createdAt'];
//     countShare = json['countShare'];
//     countCall = json['countCall'];
//     countWhatsApp = json['countWhatsApp'];
//     countView = json['countView'];
//     beepCount = json['beepCount'];
//     feature = json['feature'];
//     refresh = json['refresh'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     if (user != null) {
//       data['user'] = user!.toJson();
//     }
//     data['isLikes'] = isLikes;
//     data['isSave'] = isSave;
//     data['isFollowe'] = isFollowe;
//     data['postId'] = postId;
//     data['images'] = images;
//     data['carMake'] = carMake;
//     data['imageCarMake'] = imageCarMake;
//     data['carModel'] = carModel;
//     data['carTrim'] = carTrim;
//     data['modelYear'] = modelYear;
//     data['fuel'] = fuel;
//     data['transmission'] = transmission;
//     data['driveSystem'] = driveSystem;
//     data['litters'] = litters;
//     data['cylinder'] = cylinder;
//     data['engineAspirated'] = engineAspirated;
//     data['carmakeOrigin'] = carmakeOrigin;
//     data['regionalSpecs'] = regionalSpecs;
//     data['bodyCategory'] = bodyCategory;
//     data['steeringSide'] = steeringSide;
//     data['doors'] = doors;
//     data['specsTrim'] = specsTrim;
//     data['seats'] = seats;
//     data['sunRoof'] = sunRoof;
//     data['conversionBody'] = conversionBody;
//     data['warranty'] = warranty;
//     data['sellingUAEOnly'] = sellingUAEOnly;
//     data['paymentMethod'] = paymentMethod;
//     data['sellingPriceasking'] = sellingPriceasking;
//     data['sellingPriceNumber'] = sellingPriceNumber;
//     data['monthlyPriceasking'] = monthlyPriceasking;
//     data['monthlyPriceNumder'] = monthlyPriceNumder;
//     data['mobile'] = mobile;
//     data['whatsapp'] = whatsapp;
//     data['intColor'] = intColor;
//     data['extColor'] = extColor;
//     data['millageKm'] = millageKm;
//     data['millageMill'] = millageMill;
//     data['motorWord'] = motorWord;
//     data['location'] = location;
//     data['category1'] = category1;
//     data['category2'] = category2;
//     data['report'] = report;
//     data['sold'] = sold;
//     data['likeCount'] = likeCount;
//     data['saveCount'] = saveCount;
//     data['createdAt'] = createdAt;
//     data['countShare'] = countShare;
//     data['countCall'] = countCall;
//     data['countWhatsApp'] = countWhatsApp;
//     data['countView'] = countView;
//     data['beepCount'] = beepCount;
//     data['feature'] = feature;
//     data['refresh'] = refresh;
//     return data;
//   }
// }
//
// class User {
//   String? firstName;
//   String? lastName;
//   String? firstNameArabic;
//   String? lastNameArabic;
//   String? id;
//   String? userName;
//   String? imageLogo;
//   String? age;
//   String? gender;
//   String? nationality;
//   String? city;
//   String? subscriberType;
//   String? businessCity;
//   String? businessActivity;
//   String? otherBusinessActivity;
//   String? latitude;
//   String? longitude;
//
//   User(
//       {this.firstName,
//         this.lastName,
//         this.firstNameArabic,
//         this.lastNameArabic,
//         this.id,
//         this.userName,
//         this.imageLogo,
//         this.age,
//         this.gender,
//         this.nationality,
//         this.city,
//         this.subscriberType,
//         this.businessCity,
//         this.businessActivity,
//         this.otherBusinessActivity,
//         this.latitude,
//         this.longitude});
//
//   User.fromJson(Map<String, dynamic> json) {
//     firstName = json['firstName'];
//     lastName = json['lastName'];
//     firstNameArabic = json['firstNameArabic'];
//     lastNameArabic = json['lastNameArabic'];
//     id = json['id'];
//     userName = json['userName'];
//     imageLogo = json['imageLogo'];
//     age = json['age'];
//     gender = json['gender'];
//     nationality = json['nationality'];
//     city = json['city'];
//     subscriberType = json['subscriberType'];
//     businessCity = json['businessCity'];
//     businessActivity = json['businessActivity'];
//     otherBusinessActivity = json['otherBusinessActivity'];
//     latitude = json['latitude'];
//     longitude = json['longitude'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['firstName'] = firstName;
//     data['lastName'] = lastName;
//     data['firstNameArabic'] = firstNameArabic;
//     data['lastNameArabic'] = lastNameArabic;
//     data['id'] = id;
//     data['userName'] = userName;
//     data['imageLogo'] = imageLogo;
//     data['age'] = age;
//     data['gender'] = gender;
//     data['nationality'] = nationality;
//     data['city'] = city;
//     data['subscriberType'] = subscriberType;
//     data['businessCity'] = businessCity;
//     data['businessActivity'] = businessActivity;
//     data['otherBusinessActivity'] = otherBusinessActivity;
//     data['latitude'] = latitude;
//     data['longitude'] = longitude;
//     return data;
//   }
// }
//
// // import 'package:json_annotation/json_annotation.dart';
// //
// // part 'post_model.g.dart';
// //
// // @JsonSerializable()
// // class Post {
// //   final String userId;
// //   final String? userName;
// //   final String? imageLogo;
// //   final String? age;
// //   final String? gender;
// //   final String? nationality;
// //   final String? city;
// //   final String? subscriberType;
// //   final String? businessCity;
// //   final String? businessActivity;
// //   final String? otherBusinessActivity;
// //   final String? latitude;
// //   final String? longitude;
// //   final List<String> images;
// //   final int? id;
// //   final String? carMake;
// //   final String? carModel;
// //   final String? carTrim;
// //   final String? modelYear;
// //   final String? fuel;
// //   final String? transmission;
// //   final String? driveSystem;
// //   final String? litters;
// //   final String? cylinder;
// //   final String? engineAspirated;
// //   final String? carCondition;
// //   final String? carmakeOrigin;
// //   final String? regionalSpecs;
// //   final String? bodyCategory;
// //   final String? steeringSide;
// //   final String? doors;
// //   final String? specsTrim;
// //   final String? seats;
// //   final String? sunRoof;
// //   final String? conversionBody;
// //   final String? warranty;
// //   final String? sellingUAEOnly;
// //   final String? paymentMethod;
// //   final String? sellingPriceasking;
// //   final int? sellingPriceNumber;
// //   final String? monthlyPriceasking;
// //   final int? monthlyPriceNumder;
// //   final String? mobile;
// //   final String? whatsapp;
// //   final String? intColor;
// //   final String? extColor;
// //   final String? millageKm;
// //   final int? millageMill;
// //   final String? motorWord;
// //   final String? location;
// //   final String? category1;
// //   final String? category2;
// //   final int? report;
// //   final bool? sold;
// //   final int? likeCount;
// //   final int? saveCount;
// //   final String? createdAt;
// //
// //
// //   Post({
// //     required this.userId,
// //     this.userName,
// //     this.imageLogo,
// //     this.city,
// //     this.subscriberType,
// //     this.businessCity,
// //     this.businessActivity,
// //     this.otherBusinessActivity,
// //     this.latitude,
// //     this.longitude,
// //     required this.images,
// //     this.id,
// //     this.carMake,
// //     this.carModel,
// //     this.carTrim,
// //     this.modelYear,
// //     this.fuel,
// //     this.transmission,
// //     this.driveSystem,
// //     this.litters,
// //     this.cylinder,
// //     this.engineAspirated,
// //     this.carCondition,
// //     this.carmakeOrigin,
// //     this.regionalSpecs,
// //     this.bodyCategory,
// //     this.steeringSide,
// //     this.doors,
// //     this.specsTrim,
// //     this.seats,
// //     this.sunRoof,
// //     this.conversionBody,
// //     this.warranty,
// //     this.sellingUAEOnly,
// //     this.paymentMethod,
// //     this.mobile,
// //     this.whatsapp,
// //     this.category1,
// //     this.category2,
// //     this.age,
// //     this.saveCount,
// //     this.nationality,
// //     this.gender,
// //     this.intColor,
// //     this.extColor,
// //     this.millageKm,
// //     this.millageMill,
// //     this.location,
// //     this.monthlyPriceasking,
// //     this.monthlyPriceNumder,
// //     this.sellingPriceasking,
// //     this.sellingPriceNumber,
// //     this.likeCount,
// //     this.report,
// //     this.motorWord,
// //     this.sold,
// //     required this.createdAt,
// //   });
// //
// //   factory Post.fromJson(Map<String, dynamic> json) => _$PostFromJson(json);
// //
// //   Map<String, dynamic> toJson() => _$PostToJson(this);
// // }
// //
// // @JsonSerializable()
// // class PostResponse {
// //   final List<Post> posts;
// //
// //   PostResponse({required this.posts});
// //
// //   factory PostResponse.fromJson(Map<String, dynamic> json) => _$PostResponseFromJson(json);
// //
// //   Map<String, dynamic> toJson() => _$PostResponseToJson(this);
// // }
