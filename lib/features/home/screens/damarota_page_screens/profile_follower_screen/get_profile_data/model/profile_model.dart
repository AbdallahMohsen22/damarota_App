import 'dart:convert';

import '../../../profile_subscriber_screen/sub_contract/enum/agreement_enum.dart';

class UserProfile {
  String? id;
  String? firstName;
  String? lastName;
  String? age;
  String? gender;
  String? nationality;
  String? city;
  String? countryLife;
  String? firstNameArabic;
  String? lastNameArabic;
  String? whatsAppNumber;
  String? phoneNumber;
  String? userName;
  String? email;
  String? gmailAccount;
  String? imageLogo;
  String? imageCover;
  String? imageID;
  String? imageLicense;
  String? imageContract;
  String? imageReceipt;
  String? tradName;
  String? longitude;
  String? latitude;
  String? subscriberType;
  String? businessCity;
  String? businessZone;
  String? businessGate;
  String? businessActivity;
  String? otherBusinessActivity;
  List<String>? motorGate;
  String? about;
  String? shopOn;
  String? dateTime;
  String? usersType;

  // ── General ──────────────────────────────────────────────
  int? countPosts;
  int? countVisitor;

  // ── Post-level stats (countPost*) ───────────────────────────
  int? countPostLike;
  int? countPostSave;
  int? countPostReport;
  int? countPostBeep;
  int? countPostCall;
  int? countPostShare;
  int? countPostSold;
  int? countPostToday;
  int? countPostView;
  int? countPostWhatsApp;

  // ── Story-level stats (countStory*) ─────────────────────────
  int? countStory;
  int? countStoryLike;
  int? countStoryBeep;
  int? countStoryCall;
  int? countStoryShare;
  int? countStoryView;
  int? countStoryWhatsApp;

  // ── Reels-level stats (countReels*) ─────────────────────────
  int? countReels;
  int? countReelsLike;
  int? countReelsBeep;
  int? countReelsCall;
  int? countReelsShare;
  int? countReelsView;
  int? countReelsWhatsApp;

  int? followerCount;
  int? followedCount;
  bool? emailConfirmed;
  bool? isVerified;
  bool? isVerifiedSeller;
  SubscriptionStepStatus? receiptStatus;
  SubscriptionStepStatus? contractStatus;
  Map<String, String>? socialLinks;
  String? subscriptionTier;
  double? budget;
  List<String>? motorWorld;

  UserProfile({
    this.id,
    this.firstName,
    this.lastName,
    this.age,
    this.gender,
    this.nationality,
    this.city,
    this.countryLife,
    this.firstNameArabic,
    this.lastNameArabic,
    this.whatsAppNumber,
    this.phoneNumber,
    this.userName,
    this.email,
    this.gmailAccount,
    this.imageLogo,
    this.imageCover,
    this.imageID,
    this.imageLicense,
    this.imageContract,
    this.imageReceipt,
    this.tradName,
    this.longitude,
    this.latitude,
    this.subscriberType,
    this.businessCity,
    this.businessZone,
    this.businessGate,
    this.businessActivity,
    this.otherBusinessActivity,
    this.motorGate,
    this.about,
    this.shopOn,
    this.dateTime,
    this.usersType,
    this.countPosts,
    this.countVisitor,
    this.countPostLike,
    this.countPostSave,
    this.countPostReport,
    this.countPostBeep,
    this.countPostCall,
    this.countPostShare,
    this.countPostSold,
    this.countPostToday,
    this.countPostView,
    this.countPostWhatsApp,
    this.countStory,
    this.countStoryLike,
    this.countStoryBeep,
    this.countStoryCall,
    this.countStoryShare,
    this.countStoryView,
    this.countStoryWhatsApp,
    this.countReels,
    this.countReelsLike,
    this.countReelsBeep,
    this.countReelsCall,
    this.countReelsShare,
    this.countReelsView,
    this.countReelsWhatsApp,
    this.followerCount,
    this.followedCount,
    this.emailConfirmed,
    this.isVerified,
    this.isVerifiedSeller,
    this.receiptStatus,
    this.contractStatus,
    this.socialLinks,
    this.subscriptionTier,
    this.budget,
    this.motorWorld,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    List<String> parseMotorGate(dynamic data) {
      if (data == null) return [];

      if (data is String) {
        try {
          final decoded = jsonDecode(data);
          if (decoded is List) {
            return decoded
                .map((e) => e.toString())
                .whereType<String>()
                .toList();
          }
          return data
              .split(',')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList();
        } catch (e) {
          return data
              .split(',')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList();
        }
      }

      if (data is List) {
        return data.map((e) => e.toString()).whereType<String>().toList();
      }

      return [];
    }

    return UserProfile(
      id: json['id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      age: json['age']?.toString(),
      gender: json['gender'],
      nationality: json['nationality'],
      city: json['city'],
      countryLife: json['countryLife'],
      firstNameArabic: json['firstNameArabic'],
      lastNameArabic: json['lastNameArabic'],
      whatsAppNumber: json['whatsAppNumber'],
      phoneNumber: json['phoneNumber'],
      userName: json['userName'],
      email: json['email'],
      gmailAccount: (json['GmailAccount'] ?? json['gmailAccount'])?.toString(),
      imageLogo: json['imageLogo'],
      imageCover: json['imageCover'],
      imageID: json['imageID'],
      imageLicense: json['imageLicense'],
      imageContract: json['imageContract'],
      imageReceipt: json['imageReceipt'],
      tradName: json['tradName'],
      longitude: json['longitude'],
      latitude: json['latitude'],
      subscriberType: json['subscriberType'],
      businessCity: json['businessCity'],
      businessZone: json['businessZone'],
      businessGate: json['businessGate'],
      businessActivity: json['businessActivity'],
      otherBusinessActivity: json['otherBusinessActivity'],
      about: json['about'],
      shopOn: json['shopOn'],
      dateTime: json['dateTime'],
      usersType: json['usersType'],
      countPosts: json['countPosts'],
      countVisitor: json['countVisitor'],
      countPostLike: json['countPostLike'],
      countPostSave: json['countPostSave'],
      countPostReport: json['countPostReport'],
      countPostBeep: json['countPostBeep'],
      countPostCall: json['countPostCall'],
      countPostShare: json['countPostShare'],
      countPostSold: json['countPostSold'],
      countPostToday: json['countPostToday'],
      countPostView: json['countPostView'],
      countPostWhatsApp: json['countPostWhatsApp'],
      countStory: json['countStory'],
      countStoryLike: json['countStoryLike'],
      countStoryBeep: json['countStoryBeep'],
      countStoryCall: json['countStoryCall'],
      countStoryShare: json['countStoryShare'],
      countStoryView: json['countStoryView'],
      countStoryWhatsApp: json['countStoryWhatsApp'],
      countReels: json['countReels'],
      countReelsLike: json['countReelsLike'],
      countReelsBeep: json['countReelsBeep'],
      countReelsCall: json['countReelsCall'],
      countReelsShare: json['countReelsShare'],
      countReelsView: json['countReelsView'],
      countReelsWhatsApp: json['countReelsWhatsApp'],
      followerCount: json['followerCount'],
      followedCount: json['followedCount'],
      emailConfirmed: json['emailConfirmed'],
      isVerified: json['isVerified'],
      isVerifiedSeller: json['isVerifiedSeller'],
      subscriptionTier: json['subscriptionTier'],
      motorGate: parseMotorGate(json['motorGate']),
      motorWorld: parseMotorGate(json['motorWorld']),
      budget: json['budget'] != null
          ? double.tryParse(json['budget'].toString())
          : null,
      socialLinks: json['socialLinks'] != null
          ? Map<String, String>.from(
              (json['socialLinks'] as Map).map(
                (k, v) => MapEntry(k.toString(), v.toString()),
              ),
            )
          : null,
      receiptStatus: json['receiptStatus'] != null
          ? SubscriptionStepStatus.values[json['receiptStatus'] as int]
          : null,
      contractStatus: json['contractStatus'] != null
          ? SubscriptionStepStatus.values[json['contractStatus'] as int]
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['firstName'] = firstName;
    data['lastName'] = lastName;
    data['age'] = age;
    data['gender'] = gender;
    data['nationality'] = nationality;
    data['city'] = city;
    data['countryLife'] = countryLife;
    data['firstNameArabic'] = firstNameArabic;
    data['lastNameArabic'] = lastNameArabic;
    data['whatsAppNumber'] = whatsAppNumber;
    data['phoneNumber'] = phoneNumber;
    data['userName'] = userName;
    data['email'] = email;
    data['GmailAccount'] = gmailAccount;
    data['gmailAccount'] = gmailAccount;
    data['imageLogo'] = imageLogo;
    data['imageCover'] = imageCover;
    data['imageID'] = imageID;
    data['imageLicense'] = imageLicense;
    data['imageContract'] = imageContract;
    data['imageReceipt'] = imageReceipt;
    data['tradName'] = tradName;
    data['longitude'] = longitude;
    data['latitude'] = latitude;
    data['subscriberType'] = subscriberType;
    data['businessCity'] = businessCity;
    data['businessZone'] = businessZone;
    data['businessGate'] = businessGate;
    data['businessActivity'] = businessActivity;
    data['otherBusinessActivity'] = otherBusinessActivity;
    data['motorGate'] = motorGate;
    data['about'] = about;
    data['shopOn'] = shopOn;
    data['dateTime'] = dateTime;
    data['usersType'] = usersType;
    data['countPosts'] = countPosts;
    data['countVisitor'] = countVisitor;
    data['countPostLike'] = countPostLike;
    data['countPostSave'] = countPostSave;
    data['countPostReport'] = countPostReport;
    data['countPostBeep'] = countPostBeep;
    data['countPostCall'] = countPostCall;
    data['countPostShare'] = countPostShare;
    data['countPostSold'] = countPostSold;
    data['countPostToday'] = countPostToday;
    data['countPostView'] = countPostView;
    data['countPostWhatsApp'] = countPostWhatsApp;
    data['countStory'] = countStory;
    data['countStoryLike'] = countStoryLike;
    data['countStoryBeep'] = countStoryBeep;
    data['countStoryCall'] = countStoryCall;
    data['countStoryShare'] = countStoryShare;
    data['countStoryView'] = countStoryView;
    data['countStoryWhatsApp'] = countStoryWhatsApp;
    data['countReels'] = countReels;
    data['countReelsLike'] = countReelsLike;
    data['countReelsBeep'] = countReelsBeep;
    data['countReelsCall'] = countReelsCall;
    data['countReelsShare'] = countReelsShare;
    data['countReelsView'] = countReelsView;
    data['countReelsWhatsApp'] = countReelsWhatsApp;
    data['followerCount'] = followerCount;
    data['followedCount'] = followedCount;
    data['emailConfirmed'] = emailConfirmed;
    data['isVerified'] = isVerified;
    data['isVerifiedSeller'] = isVerifiedSeller;
    data['receiptStatus'] = receiptStatus?.index;
    data['contractStatus'] = contractStatus?.index;
    data['socialLinks'] = socialLinks;
    data['subscriptionTier'] = subscriptionTier;
    data['motorWorld'] = motorWorld;
    data['budget'] = budget;
    return data;
  }

  UserProfile copyWithCounts({
    int? countPosts,
    int? countPostSold,
    int? countStory,
    int? countReels,
    int? countPostLike,
    int? countPostSave,
    int? countPostBeep,
    int? countVisitor,
    int? followerCount,
    int? followedCount,
    int? countPostToday,
    SubscriptionStepStatus? receiptStatus,
    SubscriptionStepStatus? contractStatus,
    Map<String, String>? socialLinks,
  }) {
    return UserProfile(
      id: id,
      firstName: firstName,
      lastName: lastName,
      age: age,
      gender: gender,
      nationality: nationality,
      city: city,
      countryLife: countryLife,
      firstNameArabic: firstNameArabic,
      lastNameArabic: lastNameArabic,
      whatsAppNumber: whatsAppNumber,
      phoneNumber: phoneNumber,
      userName: userName,
      email: email,
      gmailAccount: gmailAccount,
      imageLogo: imageLogo,
      imageCover: imageCover,
      imageID: imageID,
      imageLicense: imageLicense,
      imageContract: imageContract,
      imageReceipt: imageReceipt,
      tradName: tradName,
      longitude: longitude,
      latitude: latitude,
      subscriberType: subscriberType,
      businessCity: businessCity,
      businessZone: businessZone,
      businessGate: businessGate,
      businessActivity: businessActivity,
      otherBusinessActivity: otherBusinessActivity,
      motorGate: motorGate,
      about: about,
      shopOn: shopOn,
      dateTime: dateTime,
      usersType: usersType,
      emailConfirmed: emailConfirmed,
      isVerified: isVerified,
      isVerifiedSeller: isVerifiedSeller,
      subscriptionTier: subscriptionTier,
      motorWorld: motorWorld,
      budget: budget,

      // unrelated counters carried over unchanged
      countPostReport: countPostReport,
      countPostCall: countPostCall,
      countPostShare: countPostShare,
      countPostView: countPostView,
      countPostWhatsApp: countPostWhatsApp,
      countStoryLike: countStoryLike,
      countStoryBeep: countStoryBeep,
      countStoryCall: countStoryCall,
      countStoryShare: countStoryShare,
      countStoryView: countStoryView,
      countStoryWhatsApp: countStoryWhatsApp,
      countReelsLike: countReelsLike,
      countReelsBeep: countReelsBeep,
      countReelsCall: countReelsCall,
      countReelsShare: countReelsShare,
      countReelsView: countReelsView,
      countReelsWhatsApp: countReelsWhatsApp,
      socialLinks: socialLinks ?? this.socialLinks,
      receiptStatus: receiptStatus ?? this.receiptStatus,
      contractStatus: contractStatus ?? this.contractStatus,

      // overridable counters
      countPosts: countPosts ?? this.countPosts,
      countPostSold: countPostSold ?? this.countPostSold,
      countStory: countStory ?? this.countStory,
      countReels: countReels ?? this.countReels,
      countPostLike: countPostLike ?? this.countPostLike,
      countPostSave: countPostSave ?? this.countPostSave,
      countPostBeep: countPostBeep ?? this.countPostBeep,
      countVisitor: countVisitor ?? this.countVisitor,
      followerCount: followerCount ?? this.followerCount,
      followedCount: followedCount ?? this.followedCount,
      countPostToday: countPostToday ?? this.countPostToday,
    );
  }
}
