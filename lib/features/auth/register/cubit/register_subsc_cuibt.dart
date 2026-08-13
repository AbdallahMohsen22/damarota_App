// ignore_for_file: non_constant_identifier_names
import 'dart:developer';
import 'dart:io';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/features/auth/register/cubit/register_cubit.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/sub_contract/cubit/agreements_cubit.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/GeneralService/BusinessLocationService.dart';
import '../../../../core/cache_helper.dart';
import '../../../../core/shared_constants.dart';
import '../../login/model/UserModel.dart';

class RegisterSubsCubits extends Cubit<RegisterStates> {
  RegisterSubsCubits() : super(RegisterInitial());

  static RegisterSubsCubits get(context) => BlocProvider.of(context);

  final formKey = GlobalKey<FormState>();
  final formKey2 = GlobalKey<FormState>();

  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController firstNameArController = TextEditingController();
  TextEditingController lastNameArController = TextEditingController();
  TextEditingController userNameController = TextEditingController();
  TextEditingController phoneNumberController = TextEditingController();
  TextEditingController whatsNumberController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController subscriberValueController = TextEditingController();
  TextEditingController TradNameController = TextEditingController();
  TextEditingController SubscriberTypeController = TextEditingController();
  TextEditingController BusinessCityController = TextEditingController();
  TextEditingController BusinessZoneController = TextEditingController();
  TextEditingController BusinessGateController = TextEditingController();
  TextEditingController BusinessActivityController = TextEditingController();
  TextEditingController CityController = TextEditingController();
  TextEditingController OtherBusinessActivityController =
      TextEditingController();
  TextEditingController MotoGateController = TextEditingController();
  TextEditingController aboutController = TextEditingController();
  TextEditingController ShopOnController = TextEditingController();
  String? type;
  double? longitude;
  double? latitude;
  File? profileImageFile;
  File? coverImageFile;
  File? idImageFile;
  File? ImageLicense;
  File? ImageContract;
  File? ImageReceipt;

  // Contract and Receipt data for registration
  bool contractAccepted = false;
  bool contractDataSaved = false; // Track if contract data has been saved
  String? receiptPaymentMethod;
  String? receiptAmount;
  bool receiptDataSaved = false; // Track if receipt data has been saved

  ///subscriberValue
  // String subscriberValue = "Company";
  String? subscriberValue;
  String? userType;
  // var subscriberList = [
  //   "Company - 1 AED (Unlimited)",
  //   "Showroom - 1 AED (Unlimited)",
  //   "Dealer - Free",
  //   "Trader - Free",
  //   "Broker - Free",
  // ];

  var subscriberList = [
    "Company - 1 AED (Unlimited)",
    "Showroom - 1 AED (Unlimited)",
    "Freelancer - Free", // القيمة الحقيقية اللي هتتبعت تفضل Dealer (بنعملها map في normalizeSubscriberType)
    "Trader - Free",
    "Broker - Free",
  ];

  /**
   *   var subscriberList = [
      "Company     1 AED (Unlimited)",
      "Showroom    1 AED (Unlimited)",
      "Dealer      (free) ",
      "Trader      (free) ",
      "Broker      (free) ",
      ];
   */
  // String? subscriberPersonalValue ;
  var subscriberPersonalList = ['Owner    (free)'];

  //  [
  //   'Owner   (free)',
  // ];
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
  String? businessCityValue;
  List<String> businessCityNamesList = [];

  /// Subcategories for Business Zones
  String? businessZoneValue;
  List<String> businessZoneList = [];

  /// Map to hold subcategories for each Business City
  Map<String, List<String>> businessZoneMapping = {};

  Future<void> fetchBusinessCities() async {
    emit(RegisterFollowerLoadingState()); // Add loading state
    final categoryGate = CategoryGate();
    try {
      final cityZoneMap = await categoryGate.getCityZoneMapping();
      businessCityNamesList = cityZoneMap.keys
          .where((e) => e != "Jobs")
          .toList();
      businessZoneMapping = cityZoneMap;
      businessCityValue = null;
      businessZoneList = [];
      // Update zones for the selected city
      businessZoneValue = null;
      emit(RegisterFollowerSuccessState());
    } catch (e) {
      emit(
        RegisterFollowerFailedState(errorMessage: 'Failed to load cities: $e'),
      );
    }
  }

  Future<void> updateBusinessZones(String selectedCity) async {
    try {
      if (businessZoneMapping.containsKey(selectedCity)) {
        businessZoneList = businessZoneMapping[selectedCity]!;
        businessZoneValue = businessZoneList.isNotEmpty
            ? businessZoneList.first
            : null;
        emit(RegisterStateUpdate());
      }
    } catch (e) {
      // Handle error if needed
      log('Error updating business zones: $e');
    }
  }

  void onBusinessCitySelected(String city) {
    businessCityValue = city;
    updateBusinessZones(city);
    emit(RegisterStateUpdate());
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

  void updateBusinessActivityList() {
    final isShowroom = (subType ?? '').toLowerCase().contains('showroom');

    if (isShowroom) {
      businessActivityList = ['Used', 'New', 'Used-New'];
    } else {
      businessActivityList = businessActivityMapping[businessGateValue] ?? [];
    }

    if (!businessActivityList.contains(businessActivityValue)) {
      businessActivityValue = businessActivityList.isNotEmpty
          ? businessActivityList.first
          : null;
    }

    emit(RegisterStateUpdate());
  }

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

  String? businessGateValue;
  final businessGateList = ["Sell", "Auction"];

  // String? businessGatepersonalValue;
  final businessGatepersonalList = [
    'Sell',
    // 'Swap',
    // 'Sell & Swap',
  ];

  String? otherBusinessActivityValue;
  final otherBusinessActivityList = ["Local", "Export", "Local-Export"];

  List<String> motorWorldValue =
      GlobalCacheHelper.getData('motorWorld')?.split(',') ??
      ['Heigh Performance'];

  final motorWorldList = [
    'Heigh Performance Cars',
    'Old Vehicles',
    'Light & Medium Cars',
    'Commercial Vehicles',
    'Special Vehicles',
    'Modified & Custom Vehicles',
    //'Terrain',
    //'Service',
    //'Heavy'
  ];

  void updateMotorWorld(List<String> newValues) {
    motorWorldValue = List.from(newValues); // إنشاء نسخة جديدة من القائمة
    log("Updated motorWorldValue in cubit: $motorWorldValue");
    emit(RegisterStateUpdate());
  }

  changeList() {}

  UserModel? userModel;
  Result? result;

  // Method to save contract data
  void saveContractData(bool accepted) {
    contractAccepted = accepted;
    contractDataSaved = true;
    emit(RegisterStateUpdate());
  }

  // Method to save receipt data
  void saveReceiptData(String? paymentMethod, String? amount) {
    receiptPaymentMethod = paymentMethod;
    receiptAmount = amount;
    receiptDataSaved = true;
    emit(RegisterStateUpdate());
  }

  void registerSubscriber(BuildContext context) async {
    var prefs = await SharedPreferences.getInstance();
    emit(RegisterSubscriberLoadingState());

    final gmailAcount = CacheHelper.getData(key: 'gmail') ?? 'gmail.com';
    print("....................form gmail ${gmailAcount}");
    try {
      // تحقق من وجود البيانات في الحقول قبل إضافتها إلى الـ FormData
      final lastName = lastNameController.text.isNotEmpty
          ? lastNameController.text
          : '';
      final lastNameArabic = lastNameArController.text.isNotEmpty
          ? lastNameArController.text
          : '';
      final email = emailController.text.isNotEmpty ? emailController.text : '';
      final firstName = firstNameController.text.isNotEmpty
          ? firstNameController.text
          : '';
      final firstNameArabic = firstNameArController.text.isNotEmpty
          ? firstNameArController.text
          : '';
      final password = passwordController.text.isNotEmpty
          ? passwordController.text
          : 'DefaultPassword123';
      final phoneNumber = phone?.isNotEmpty ?? false ? phone! : '0000000000';

      String usernameText = userNameController.text.trim();
      if (usernameText.contains('@gmail.com')) {
        usernameText = usernameText.replaceAll('@gmail.com', '');
      }
      final username = usernameText.isNotEmpty
          ? usernameText
          : 'defaultUsername';
      final whatsAppNumber = whatsApp?.isNotEmpty ?? false
          ? whatsApp!
          : GlobalCacheHelper.getData('whatsApp');
      ;
      print("...whats App $whatsAppNumber");
      final currentLongitude = longitude != null ? longitude.toString() : '0.0';
      final currentLatitude = latitude != null ? latitude.toString() : '0.0';
      final currentCity = city?.isNotEmpty ?? false ? city! : 'Default City';
      final subscriberType = subType?.isNotEmpty ?? false
          ? subType!
          : 'Default Subscriber Type';
      final currentBusinessCity = businessCity?.toString().isNotEmpty ?? false
          ? businessCity.toString()
          : 'Default Business City';
      final currentBusinessZone = businessZone?.toString().isNotEmpty ?? false
          ? businessZone.toString()
          : 'Default Business Zone';
      final currentBusinessGate = businessGate?.toString().isNotEmpty ?? false
          ? businessGate.toString()
          : 'Sell';
      final currentBusinessActivity =
          businessActivity?.toString().isNotEmpty ?? false
          ? businessActivity.toString()
          : 'New';
      final currentOtherBusinessActivity =
          otherBusinessActivity?.toString().isNotEmpty ?? false
          ? otherBusinessActivity.toString()
          : 'Local';
      final currentShopOn = ShopOnController.text.isNotEmpty
          ? ShopOnController.text
          : 'Default Shop On';
      final currentUserType = userType?.isNotEmpty ?? false
          ? userType!
          : 'Default User Type';
      final currentTradName = firstNameController.text.isNotEmpty
          ? firstNameController.text
          : 'Default Trad Name';
      //final motorGate = motorWorldValue.join(',') ?? '';
      final motorGate = motorWorldValue.join(',');

      // إضافة تحقق من وجود الملفات قبل إضافتها
      log("profileImageFile: ${profileImageFile?.path}");
      log("coverImageFile: ${coverImageFile?.path}");
      log("ImageLicense: ${ImageLicense?.path}");
      log("ImageContract: ${ImageContract?.path}");
      log("ImageReceipt: ${ImageReceipt?.path}");
      log("motorGate..................: ${motorGate}");

      var headers = {
        ApiConstants.contentTypeTitle: ApiConstants.contentTypeBody,
        ApiConstants.tokenTitle: ApiConstants.tokenBody,
      };

      print("....................form motor gate ${motorGate}");

      FormData data = FormData();
      data.fields.addAll([
        //MapEntry('ImageID', ''),
        MapEntry('Email', email),
        MapEntry('GmailAccount', gmailAcount ?? 'gmail.com'),
        MapEntry('About', 'About'),
        MapEntry('FirstName', firstName),
        MapEntry('FirstNameArabic', firstNameArabic),
        MapEntry('LastNameArabic', lastNameArabic),
        MapEntry('LastName', lastName),
        MapEntry('Password', password),
        MapEntry('Phonenumber', phoneNumber),
        MapEntry('Username', username),
        MapEntry('WhatsAppNumber', whatsAppNumber),
        MapEntry('longitude', currentLongitude),
        MapEntry('latitude', currentLatitude),
        MapEntry('City', currentCity),
        MapEntry('SubscriberType', subscriberType),
        MapEntry('BusinessCity', currentBusinessCity),
        MapEntry('BusinessZone', currentBusinessZone),
        MapEntry('BusinessGate', currentBusinessGate),
        MapEntry('BusinessActivity', currentBusinessActivity),
        MapEntry('OtherBusinessActivity', currentOtherBusinessActivity),
        MapEntry('MotorGate', motorGate),
        MapEntry('ShopOn', currentShopOn),
        MapEntry('UsersType', currentUserType),
        MapEntry('TradName', currentTradName),
        MapEntry('DateTime', DateTime.now().toString()),
        // Contract and Receipt data
        MapEntry('ContractAccepted', contractAccepted.toString()),
        MapEntry('ReceiptPaymentMethod', receiptPaymentMethod ?? ''),
        MapEntry('ReceiptAmount', receiptAmount ?? ''),
      ]);

      // إضافة الحقول الخاصة بالصور والتحقق من وجودها
      if (profileImageFile != null) {
        data.files.add(
          MapEntry(
            'ImageLogo',
            await MultipartFile.fromFile(
              profileImageFile!.path,
              filename: 'profileImage.jpg',
            ),
          ),
        );
      } else {
        data.files.add(
          MapEntry(
            'ImageLogo',
            await MultipartFile.fromBytes([], filename: 'emptyImage.jpg'),
          ),
        );
      }

      if (coverImageFile != null) {
        data.files.add(
          MapEntry(
            'ImageCover',
            await MultipartFile.fromFile(
              coverImageFile!.path,
              filename: 'coverImage.jpg',
            ),
          ),
        );
      } else {
        data.files.add(
          MapEntry(
            'ImageCover',
            await MultipartFile.fromBytes([], filename: 'emptyImage.jpg'),
          ),
        );
      }

      if (ImageLicense != null) {
        data.files.add(
          MapEntry(
            'ImageLicense',
            await MultipartFile.fromFile(
              ImageLicense!.path,
              filename: 'licenseImage.jpg',
            ),
          ),
        );
      } else {
        data.files.add(
          MapEntry(
            'ImageLicense',
            await MultipartFile.fromBytes([], filename: 'emptyImage.jpg'),
          ),
        );
      }

      if (ImageContract != null) {
        data.files.add(
          MapEntry(
            'ImageContract',
            await MultipartFile.fromFile(
              ImageContract!.path,
              filename: 'contractImage.jpg',
            ),
          ),
        );
      } else {
        data.files.add(
          MapEntry(
            'ImageContract',
            await MultipartFile.fromBytes([], filename: 'emptyImage.jpg'),
          ),
        );
      }

      if (ImageReceipt != null) {
        data.files.add(
          MapEntry(
            'ImageReceipt',
            await MultipartFile.fromFile(
              ImageReceipt!.path,
              filename: 'receiptImage.jpg',
            ),
          ),
        );
      } else {
        data.files.add(
          MapEntry(
            'ImageReceipt',
            await MultipartFile.fromBytes([], filename: 'emptyImage.jpg'),
          ),
        );
      }
      if (idImageFile != null) {
        data.files.add(
          MapEntry(
            'ImageID', // ← هذا اسم الحقل الذي يتوقعه الـ API
            await MultipartFile.fromFile(
              idImageFile!.path,
              filename: 'idImage.jpg',
            ),
          ),
        );
      } else {
        data.files.add(
          MapEntry(
            'ImageID',
            await MultipartFile.fromBytes([], filename: 'emptyImage.jpg'),
          ),
        );
      }

      // تنفيذ الاتصال بالـ API
      var dio = Dio();
      log("API Call=====>>> ${data.fields}");

      var response = await dio.request(
        '${ApiConstants.apiBaseUrl}${ApiConstants.registerSubscriber}',
        options: Options(method: 'POST', headers: headers),
        data: data,
      );

      if (response.statusCode == 200) {
        log("API statusCode=====>>> ${response.statusCode}");
        log("API Response=====>>> ${response.data}");
        userModel = UserModel.fromJson(response.data);
        log("Roles=====>>> ${userModel!.result!.roles!.first}");

        // Try to submit contract and receipt if contract was accepted
        // Wrap in try-catch to continue registration even if this fails
        if (contractAccepted) {
          try {
            print("contractAccepted=====>>> $contractAccepted");
            // Check if AgreementsCubit is available in context
            try {
              final agreementsCubit = context.read<AgreementsCubit>();
              await agreementsCubit.submitReceiptAndContractRegistration(
                userModel!.result!.id!,
                receiptPaymentMethod ?? '',
                receiptAmount ?? '',
              );
            } catch (e) {
              // AgreementsCubit not available in context, create a new instance
              log("AgreementsCubit not in context, creating new instance: $e");
              final agreementsCubit = AgreementsCubit(dio: Dio());
              await agreementsCubit.submitReceiptAndContractRegistration(
                userModel!.result!.id!,
                receiptPaymentMethod ?? '',
                receiptAmount ?? '',
              );
            }
          } catch (e) {
            // Log error but continue with registration
            log("Error submitting contract/receipt: $e");
            // Continue with registration process - don't fail registration if this fails
          }
        }
        if (userModel!.result!.roles!.first == 'Subscriber') {
          // final userData = userModel!.result!;
          // AppCubit.get(context).saveUserData(
          //   uId: userData.id!,
          //   roles: userData.roles!.first,
          //   userToken: userData.token!,
          //   userName: userData.username ?? "Subscriber",
          //   profileType: "subscriber",
          //   isAuth :true,
          //   isSignIn : true,
          // );
          CacheHelper.saveData(
            key: "email",
            value: emailController.text.trim(),
          );
          CacheHelper.saveData(
            key: "password",
            value: passwordController.text.trim(),
          );
          CacheHelper.saveData(key: "emailConfirmed", value: false); // مهم جداً
          emit(RegisterSubscriberSuccessState());
        }
      } else {
        final errorMessage =
            response.statusMessage ?? 'An unknown error occurred';
        emit(RegisterSubscriberFailedState(errorMessage: errorMessage));
        log("API Response=====>>> ${response.statusMessage}");
        log(".............Error: ${response.statusMessage}");
        log(".................API Response: ${response.data}");
      }
    } catch (e, stacktrace) {
      if (e is DioException) {
        log('stackTrace: $stacktrace');
        if (e.response != null && e.response!.statusCode == 400) {
          final errorMessage =
              e.response!.data['messages'] ?? 'An unknown error occurred';
          log('API Response[400]==>>$errorMessage');
          emit(RegisterSubscriberFailedState(errorMessage: errorMessage));
        } else {
          final errorMessage = e.message ?? 'An unknown error occurred';
          log('Error====>>>>>> $errorMessage');
          Constants.showToast(
            msg: "Try again later!",
            gravity: ToastGravity.BOTTOM,
            color: Colors.red,
          );
          emit(RegisterSubscriberFailedState(errorMessage: errorMessage));
        }
      } else {
        log('Error:=========>>>>>>> ${e.toString()}');
        emit(RegisterSubscriberFailedState(errorMessage: e.toString()));
        Constants.showToast(
          msg: e.toString(),
          gravity: ToastGravity.BOTTOM,
          color: Colors.red,
        );
      }
    }
  }

  ///register subscriber
}
