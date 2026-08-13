import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart'
    as DIO; // Import Dio's MultipartFile as dio.MultipartFile
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../../../../../core/GeneralService/BusinessLocationService.dart';
import '../../../../../../core/cache_helper.dart';
import '../../../../../../core/networking/api_constants.dart';
import '../../../../../../core/shared_constants.dart';
import '../../../../../auth/login/model/UserModel.dart';

part 'update_sub_state.dart';

class UpdateSubCubit extends Cubit<UpdateSubState> {
  UpdateSubCubit() : super(UpdateSubInitial());
  static UpdateSubCubit get(context) => BlocProvider.of(context);

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  TextEditingController ageController = TextEditingController();
  TextEditingController genderController = TextEditingController();
  TextEditingController nationalityController = TextEditingController();
  double? longitude;
  double? latitude;
  File? profileImageFile;
  File? coverImageFile;
  File? idImageFile;
  File? ImageLicense;
  File? ImageContract;
  File? ImageReceipt;
  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController firstNameArController = TextEditingController();
  TextEditingController lastNameArController = TextEditingController();
  TextEditingController userNameController = TextEditingController();
  TextEditingController phoneNumberController = TextEditingController();
  TextEditingController whatsNumberController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController gmailAccountController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController subscriberValueController = TextEditingController();
  TextEditingController aboutController = TextEditingController();
  TextEditingController shopNumberController = TextEditingController();

  String? originalImageLogo;
  String? originalImageCover;
  String? originalImageID;
  String? originalImageLicense;
  String? originalImageContract;
  String? originalImageReceipt;

  bool isImageLogoModified = false;
  bool isImageCoverModified = false;
  bool isImageIDModified = false;
  bool isImageLicenseModified = false;
  bool isImageContractModified = false;
  bool isImageReceiptModified = false;

  // String removeCountryCode(String phone) {
  //   List<String> countryCodes = ['966', '971']; // السعودية، الإمارات
  //   for (var code in countryCodes) {
  //     if (phone.startsWith(code) && phone.length > code.length) {
  //       return phone.substring(code.length);
  //     }
  //   }
  //   return phone;
  // }

  String? extractLocalNumber(String? fullPhoneNumber) {
    if (fullPhoneNumber == null || fullPhoneNumber.isEmpty) {
      return null;
    }

    // Remove all whitespace and special characters except digits
    final cleanNumber = fullPhoneNumber.replaceAll(RegExp(r'[^\d+]'), '');

    // Check if it starts with +971
    if (cleanNumber.startsWith('+971')) {
      if (cleanNumber.length > 4) {
        return cleanNumber.substring(4); // Remove +971
      } else {
        return ''; // Too short to have a valid number
      }
    } else if (cleanNumber.startsWith('971')) {
      if (cleanNumber.length > 3) {
        return cleanNumber.substring(3); // Remove 971
      } else {
        return '';
      }
    } else if (cleanNumber.startsWith('00971')) {
      if (cleanNumber.length > 5) {
        return cleanNumber.substring(5); // Remove 00971
      } else {
        return '';
      }
    } else if (cleanNumber.startsWith('05')) {
      return cleanNumber; // Already local UAE format
    }

    return cleanNumber; // Return as-is if no known pattern matched
  }

  String _cleanUsername(String username) {
    String usernameText = username.trim();
    if (usernameText.contains('@gmail.com')) {
      usernameText = usernameText.replaceAll('@gmail.com', '');
    }
    if (usernameText.contains('@damarota.com')) {
      usernameText = usernameText.replaceAll('@damarota.com', '');
    }
    return usernameText;
  }

  bool isAllowedToUpload(String imageType, String? subType) {
    switch (imageType) {
      case 'ID':
        return [
          'Owner',
          'Dealer',
          'Broker',
          'Trader',
          'Owner',
        ].contains(subType);
      case 'License':
        return ['Company', 'Showroom', 'Office'].contains(subType);
      default:
        return true;
    }
  }

  bool isAllowedToUploadLicense(String? subType) {
    return ['Company', 'Showroom', 'Office'].contains(subType ?? '');
  }

  bool isAllowedToUploadID(String? subType) {
    return ['Owner', 'Dealer', 'Broker', 'Trader'].contains(subType ?? '');
  }

  bool isAllowedToUploadRctandcont(String? subType) {
    return ['SS'].contains(subType ?? '');
  }

  String? type;

  ///subscriberValue
  String? subscriberValue;
  String? userType;
  // var subscriberList = [
  //   "Company    ",
  //   "Showroom   ",
  //   "Dealer      ",
  //   "Trader      ",
  //   "Broker      ",
  // ];

  var subscriberList = [
    "Company    ",
    "Showroom   ",
    "Freelancer  ", // القيمة الحقيقية تفضل Dealer
    "Trader      ",
    "Broker      ",
  ];

  //  var subscriberList = [
  //     "Company     1 AED (Unlimited)",
  //     "Showroom    1 AED (Unlimited)",
  //     "Dealer      (free) ",
  //     "Trader      (free) ",
  //     "Broker      (free) ",
  //     // 'Establishment',
  //     //'Auction     (free)',
  //   ];
  void updatesubscriberValue(String? value) {
    subscriberValue = value;
  }

  // String? subscriberPersonalValue ;
  var subscriberPersonalList = ['Owner'];

  String get documentLabel {
    if (subType == 'Owner') {
      return 'Passport / ID';
    } else if (['Company', 'Showroom', 'Auction'].contains(subType)) {
      return 'Trade License';
    } else if (['Dealer', 'Broker', 'Trader'].contains(subType)) {
      return 'Trade License / ID';
    }
    return 'Document'; // Default
  }

  /// Business City
  /// Business City
  String? businessCityValue;
  List<String> businessCityNamesList = [];

  /// Subcategories for Business Zones
  String? businessZoneValue;
  List<String> businessZoneList = [];

  /// Map to hold subcategories for each Business City
  Map<String, List<String>> businessZoneMapping = {};

  Future<void> fetchBusinessCities() async {
    emit(ProfileLoading());
    final categoryGate = CategoryGate();
    try {
      final cityZoneMap = await categoryGate.getCityZoneMapping();
      businessCityNamesList = cityZoneMap.keys.toList();
      businessZoneMapping = cityZoneMap;

      // هنا يمكنك تعيين القيم الافتراضية إذا كانت متوفرة
      if (businessCityValue != null &&
          businessZoneMapping.containsKey(businessCityValue)) {
        businessZoneList = businessZoneMapping[businessCityValue]!;
        if (businessZoneValue != null &&
            !businessZoneList.contains(businessZoneValue)) {
          businessZoneValue = businessZoneList.isNotEmpty
              ? businessZoneList.first
              : null;
        }
      }

      emit(ProfileSuccessState());
    } catch (e) {
      emit(ProfileError(errorMessage: 'Failed to load cities: $e'));
    }
  }

  Future<void> updateBusinessZones(String selectedCity) async {
    try {
      if (businessZoneMapping.containsKey(selectedCity)) {
        businessZoneList = businessZoneMapping[selectedCity]!
            .map((zone) => zone.trim())
            .toList();

        // الحفاظ على القيمة الحالية إذا كانت موجودة في القائمة الجديدة
        if (businessZoneValue != null &&
            businessZoneList.contains(businessZoneValue!.trim())) {
          businessZoneValue = businessZoneValue!.trim();
        } else if (businessZoneList.isNotEmpty) {
          businessZoneValue = businessZoneList.first;
        } else {
          businessZoneValue = null;
        }

        emit(ProfileStateUpdate());
      }
    } catch (e) {
      log('Error updating business zones: $e');
    }
  }

  void onBusinessCitySelected(String city) {
    businessCityValue = city;
    updateBusinessZones(city);
    emit(ProfileStateUpdate());
  }

  String? cityValue = 'Dubai';
  var cityList = [
    "Dubai",
    "Sharjah",
    "Ajman",
    "RAK",
    "Fujairah",
    "Abu Dhabi",
    "UAQ",
    'Al Ain',
  ];

  String? businessActivityValue = 'Used';

  List<String> businessPersonalActivityList = [
    'Used',
    'New',
    'Damage',
    'Used-New',
    'Used-Damage',
    'New-Damage',
    'Used-New-Damage',
  ];

  List<String> businessActivityList = [];
  Map<String, List<String>> businessActivityMapping = {
    "Sell": [
      'Used',
      'New',
      'Damage',
      'Used-New',
      'Used-Damage',
      'New-Damage',
      'Used-New-Damage',
    ],
    "Auction": ['Used', 'Damage', 'Used-Damage'],
  };

  void updatebusinessActivityValue(String? value) {
    businessActivityValue = value;
  }

  String? businessGateValue;
  final businessGateList = ["Sell", "Auction"];
  void updatebusinessGateValue(String? value) {
    businessGateValue = value;
  }

  // String? businessGatepersonalValue;
  final businessGatepersonalList = [
    'Sell',
    // 'Swap',
    // 'Sell & Swap',
  ];

  void onBusinessGateSelected(String gate) {
    businessGateValue = gate;
    businessActivityList = businessActivityMapping[gate] ?? [];
    if (businessActivityList.isNotEmpty) {
      businessActivityValue = businessActivityList.first;
    }
    emit(ProfileStateUpdate());
  }

  String? otherBusinessActivityValue;
  final otherBusinessActivityList = ["Local", "Export", "Local-Export"];

  //List<String> motorWorldValue = GlobalCacheHelper.getData('motorWorld')?.split(',') ?? ['Heigh Performance'];
  List<String> motorWorldValue = [];

  void initMotorWorld(dynamic fromApi) {
    try {
      List<String> validValues = [];

      // 1. التحقق من نوع البيانات ومعالجتها
      if (fromApi != null) {
        if (fromApi is String) {
          // حالة السلسلة النصية
          validValues = _processStringInput(fromApi);
        } else if (fromApi is List<dynamic>) {
          // حالة القائمة الديناميكية
          validValues = _processDynamicList(fromApi);
        } else if (fromApi is List<String>) {
          // حالة القائمة الجاهزة من النوع String
          validValues = _processStringList(fromApi);
        }
      }

      // 2. التحقق من الكاش إذا لم توجد بيانات صالحة
      if (validValues.isEmpty) {
        validValues = _checkCacheForValues();
      }

      // 3. استخدام القيمة الافتراضية إذا لزم الأمر
      motorWorldValue = validValues.isEmpty
          ? ['Heigh Performance']
          : validValues;

      //emit(UpdateSubSuccessState());
    } catch (e) {
      log('Error in initMotorWorld: $e');
      motorWorldValue = ['Heigh Performance'];
      // emit(UpdateSubSuccessState());
    }
  }

  // دالة مساعدة لمعالجة السلسلة النصية
  List<String> _processStringInput(String input) {
    return input
        .split(',')
        .map((s) => s.trim())
        .where((item) => motorWorldList.contains(item))
        .toList();
  }

  // دالة مساعدة لمعالجة List<dynamic>
  List<String> _processDynamicList(List<dynamic> dynamicList) {
    return dynamicList
        .map((item) => item.toString().trim())
        .where((item) => motorWorldList.contains(item))
        .toList();
  }

  // دالة مساعدة لمعالجة List<String>
  List<String> _processStringList(List<String> stringList) {
    return stringList
        .map((item) => item.trim())
        .where((item) => motorWorldList.contains(item))
        .toList();
  }

  // دالة مساعدة للتحقق من القيم في الكاش
  List<String> _checkCacheForValues() {
    final cached = GlobalCacheHelper.getData('motorWorld');
    if (cached is String) {
      return _processStringInput(cached);
    } else if (cached is List) {
      return _processDynamicList(cached);
    }
    return [];
  }

  final motorWorldList = [
    'Heigh Performance',
    'Classic',
    'Light-Medium',
    'Commercial-Transport',
    'Special purpose',
    'Modified',
    //'Terrain',
    //'Service',
    //'Heavy'
  ];

  void updateMotorWorld(List<String> newValues) {
    motorWorldValue = List.from(newValues); // إنشاء نسخة جديدة من القائمة
    log("Updated motorWorldValue in cubit: $motorWorldValue");
    //emit(UpdateSubSuccessState());
  }

  void changeList() {}

  Future<void> updateProfile(String id) async {
    emit(ProfileLoading());
    try {
      final motorGate = motorWorldValue.join(',');
      var data = DIO.FormData.fromMap({
        'ImageLogo': profileImageFile?.path != null
            ? await MultipartFile.fromFile(profileImageFile!.path)
            : "NoChange",
        'ImageCover': coverImageFile?.path != null
            ? await MultipartFile.fromFile(coverImageFile!.path)
            : "NoChange",
        'ImageID': idImageFile?.path != null
            ? await MultipartFile.fromFile(idImageFile!.path)
            : "NoChange",
        'ImageLicense': ImageLicense?.path != null
            ? await MultipartFile.fromFile(ImageLicense!.path)
            : "NoChange",
        'ImageContract': ImageContract?.path != null
            ? await MultipartFile.fromFile(ImageContract!.path)
            : "NoChange",
        'ImageReceipt': ImageReceipt?.path != null
            ? await MultipartFile.fromFile(ImageReceipt!.path)
            : "NoChange",
        "FirstName": firstNameController.text,
        "LastName": lastNameController.text,
        "FirstNameArabic": firstNameArController.text,
        "LastNameArabic": lastNameArController.text,
        "WhatsAppNumber": whatsNumberController.text,
        "Phonenumber": phoneNumberController.text,
        "Nationality": nationalityController.text,
        "Gender": genderController.text,
        "Age": ageController.text,
        "City": cityValue,

        //    "SubscriberType": subscriberValue,
        //  "BusinessCity": businessCityValue,
        //"BusinessZone": "Plate Numbers",
        //  "BusinessGate": businessGateValue,
        "BusinessActivity": businessActivityValue,
        "OtherBusinessActivity": profileBusinessActivity2,
        // "MotorGate": motorWorldList,
        "MotorGate": motorGate,
        "Username": _cleanUsername(userNameController.text),
        'Email': emailController.text,
        'GmailAccount': gmailAccountController.text,
        'TradName': lastNameArController.text,
        'longitude': longitude,
        'latitude': latitude,
        'About': aboutController.text,
        'ShopOn': shopNumberController.text,
      });

      var dio = Dio();
      log("API Call=====>>> ");
      var response = await dio.put(
        '${ApiConstants.apiBaseUrl}${ApiConstants.updateSubscriberProfile}/$uId',
        options: Options(
          method: 'PUT',
          // headers: headers,
        ),
        data: data,
      );

      if (uId != null && response.statusCode == 200) {
        logger.w("API statusCode=====>>> ${response.statusCode}");
        logger.w("API Response=====>>> ${response.data}");
        // userModel =
        //     UserModel.fromJson(response.data); //sava data into user model
        // log(
        //     "Roles=====>>> ${userModel!.result!.roles!.first}"); //roles from user model
        emit(
          UpdateSubSuccessState(),
        ); // CacheHelper.saveData(key: "uId", value: userModel!.result!.id);

        WidgetsBinding.instance.addPostFrameCallback((_) {
          // فقط هنا يتم عرض Toast بعد التأكد من أن الصفحة ما زالت نشطة
          Constants.showToast(
            msg: "Your profile is Updated",
            gravity: ToastGravity.BOTTOM,
          );
        });
        // CacheHelper.saveData(
        //     key: "Roles", value: userModel!.result!.roles!.first);
        // uId = CacheHelper.getData(key: "uId");
        // roles = CacheHelper.getData(key: "Roles");
      } else {
        emit(ProfileError(errorMessage: response.statusMessage!));
        logger.w("API Response=====>>>Error ${response.statusMessage}");
      }
    } catch (e, stactrace) {
      if (e is DioException) {
        logger.w('Error====>>>>>> ${e.message}');
        logger.w('Error====>>>>>> $stactrace');
        if (e.response!.statusCode == 400) {
          // Handle the 400 error explicitly
          logger.w(
            'API Response=====>>>>>>400 ${e.response!.data['messages']}',
          );
          emit(ProfileError(errorMessage: e.response!.data['messages']));
          Constants.showToast(
            msg: e.response!.data['messages'],
            gravity: ToastGravity.BOTTOM,
            color: Colors.red,
          );
        } else {
          // Handle other errors
          logger.w('Error====>>>>>> ${e.message}');
          Constants.showToast(
            msg: "Email or user name is already used",
            gravity: ToastGravity.BOTTOM,
            color: Colors.red,
          );
          emit(ProfileError(errorMessage: e.message!));
        }
      } else {
        // Handle other exceptions
        logger.w('Error:=========>>>>>>> ${e.toString()}');
        emit(ProfileError(errorMessage: e.toString()));
        Constants.showToast(
          msg: e.toString(),
          gravity: ToastGravity.BOTTOM,
          color: Colors.red,
        );
      }
    }
  }
}

//API Update Follower Profile
UserModel? userModel;
// void updateProfileSubscriber()async{
//   emit(RegisterFollowerLoadingState());
//   try {
//     var headers = {
//       ApiConstants.contentTypeTitle: ApiConstants.contentTypeBody,
//       ApiConstants.tokenTitle: ApiConstants.tokenBody
//     };
//     var data = FormData.fromMap({
//       'ImageLogo': await MultipartFile.fromFile(profileImageFile!.path),
//       'ImageCover': await MultipartFile.fromFile(coverImageFile!.path),
//       'ImageID': await MultipartFile.fromFile(idImageFile!.path),
//       'City': cityValue,
//       'Email': emailController.text,
//       'FirstName': firstNameController.text,
//       'FullNameArabic': fullNameController.text,
//       'LastName': lastNameController.text,
//       'Password': passwordController.text,
//       'Phonenumber': phoneNumberController.text,
//       'Username': userNameController.text,
//       'WhatsAppNumber': whatsNumberController.text,
//       'ImageLicense': '',
//       'ImageContract': '',
//       'ImageReceipt': '',
//       'TradName': '',
//       'longitude': '',
//       'latitude': '',
//       'SubscriberType': '',
//       'BusinessCity': '',
//       'BusinessZone': '',
//       'BusinessGate': '',
//       'BusinessActivity': '',
//       'OtherBusinessActivity': '',
//       'MotoGate': '',
//       'About': '',
//       'ShopOn': '',
//       'DateTime': DateTime.now()
//     });
//
//     var dio = Dio();
//     log("API Call=====>>> ");
//     var response = await dio.request(
//       '${ApiConstants.apiBaseUrl}${ApiConstants.registerFollower}',
//       options: Options(
//         method: 'POST',
//         headers: headers,
//       ),
//       data: data,
//     );
//
//
//     if (response.statusCode == 200) {
//       log("API Response=====>>> ${response.statusCode}");
//       log("API Response=====>>> ${response.data}");
//       userModel = UserModel.fromJson(response.data);
//       CacheHelper.saveData(key: "uId", value: userModel!.result!.id);
//       uId = CacheHelper.getData(key: "uId");
//       Constants.showToast(msg: "Register Success",
//           gravity: ToastGravity.BOTTOM,
//           color: Colors.green);
//
//       emit(RegisterFollowerSuccessState());
//     }
//     else{
//       emit(RegisterFollowerFailedState(errorMessage:response.statusMessage! ));
//       log("API Response=====>>> ${response.statusMessage}");
//     }
//
//   }
//   catch (e) {
//     if (e is DioException) {
//       if (e.response!.statusCode == 400) {
//         // Handle the 400 error explicitly
//         log('API Response=====>>>>>>${e.response!.data['messages']}');
//         emit(RegisterFollowerFailedState(errorMessage:e.response!.data['messages'] ));
//         Constants.showToast(msg: e.response!.data['messages'],
//             gravity: ToastGravity.BOTTOM,
//             color: Colors.red);
//       } else {
//         // Handle other errors
//         log('Error====>>>>>> ${e.message}');
//         Constants.showToast(msg:e.message!,
//             gravity: ToastGravity.BOTTOM,
//             color: Colors.red);
//         emit(RegisterFollowerFailedState(errorMessage:e.message!));
//       }
//     } else {
//       // Handle other exceptions
//       log('Error:=========>>>>>>> ${e.toString()}');
//       emit(RegisterFollowerFailedState(errorMessage:e.toString()));
//       Constants.showToast(msg:e.toString(),
//           gravity: ToastGravity.BOTTOM,
//           color: Colors.red);
//     }
//   }
//
// }
