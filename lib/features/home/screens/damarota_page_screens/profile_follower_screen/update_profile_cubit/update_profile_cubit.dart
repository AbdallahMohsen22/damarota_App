import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../../../../../core/GeneralService/Countries_service.dart';
import '../../../../../../core/cache_helper.dart';
import '../../../../../../core/networking/api_constants.dart';
import '../../../../../../core/shared_constants.dart';
import '../../../../../auth/login/model/UserModel.dart';
import '../../../../../post_plate_jobs_form/data/post_form_constants.dart';

// Events
abstract class ProfileEvent {}

class FetchProfileEvent extends ProfileEvent {}

class UpdateProfileEvent extends ProfileEvent {
  final String newName;

  UpdateProfileEvent(this.newName);
}

// States
abstract class ProfileState {}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final String name;

  ProfileLoaded(this.name);
}

class CountriesLoaded extends ProfileState {}

class ProfileError extends ProfileState {
  final String errorMessage;

  ProfileError({required this.errorMessage});
}

class ProfileUpdated extends ProfileState {
  ProfileUpdated();
}

// Cubit
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit() : super(ProfileInitial());

  static ProfileCubit? get(context) => BlocProvider.of(context);

  final formKey = GlobalKey<FormState>();

  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController userNameController = TextEditingController();
  TextEditingController phoneNumberController = TextEditingController();
  TextEditingController whatsNumberController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController gmailAccountController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController firstNameArController = TextEditingController();
  TextEditingController lastNameArController = TextEditingController();
  TextEditingController ageController = TextEditingController();
  TextEditingController genderController = TextEditingController();
  TextEditingController nationalityController = TextEditingController();
  double? longitude;
  double? latitude;
  File? profileImageFile;
  File? coverImageFile;
  File? idImageFile;
  String? originalImageLogo;
  String? originalImageCover;
  String? originalImageID;

  /////////////////////////////////////////////////
  // String cityValue = "United Arab Emirates";
  // var cityList = [
  //   "United Arab Emirates",
  //   "Egypt",
  //   "Saudi Arabia",
  //   "Kuwait",
  //   "Qatar",
  //   "Bahrain",
  //   "Oman",
  //   "Yemen",
  //   "Jordan",
  //   "Iraq",
  //   // "Syria",
  //   "Lebanon",
  //   "Palestine",
  // ];
  String? cityValue;
  String? city2Value;

  List<String> countryList = [];
  List<String> cityList = [];
  List<CountryState> _allCountries = [];

  // تحميل الدول
  Future<void> loadCountries() async {
    try {
      _allCountries = await LocationService.loadCountries();
      countryList = _allCountries
          .map((c) => c.name)
          .where((name) => name != 'Israel')
          .toList();

      // إذا كانت هناك قيمة محفوظة، تحقق من صلاحيتها
      if (cityValue != null && !countryList.contains(cityValue)) {
        cityValue = null;
      }

      emit(CountriesLoaded());
    } catch (e) {
      emit(ProfileError(errorMessage: e.toString()));
    }
  }

  // تحديث المدن حسب الدولة المختارة
  void updateStatesForCountry(String countryName) {
    final selected = _allCountries.firstWhere(
      (c) => c.name.trim().toLowerCase() == countryName.trim().toLowerCase(),
      orElse: () => CountryState(name: '', states: []),
    );

    final Set<String> seen = <String>{};
    cityList =
        selected.states
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .where((s) => seen.add(s))
            .toList()
          ..sort();

    // ⚠️ إذا كانت المدينة المختارة غير موجودة في القائمة الجديدة، امسحها
    if (city2Value != null && !cityList.contains(city2Value!)) {
      city2Value = null;
      // يمكنك مسح الكاش أيضًا
      GlobalCacheHelper.removeData('city');
    }

    emit(CountriesLoaded());
  }

  ////////////////////////////////////
  String genderValue = 'Male';
  List<String> genderList = ['Male', 'Female'];
  String selectedNationality = 'Emirati';
  // List<String> nationalities = [
  //   'Emirati',
  //   'Egyptian',
  //   'Saudi',
  //   'Algerian',
  //   'Moroccan',
  //   'Tunisian',
  //   'Libyan',
  //   'Sudanese',
  //   'Yemeni',
  //   'Iraqi',
  //   // 'Syrian',
  //   'Lebanese',
  //   'Jordanian',
  //   'Palestinian',
  //   'Kuwaiti',
  //   'Bahraini',
  //   'Qatari',
  //   'Omani',
  //   'Mauritanian',
  //   'Somali',
  //   'Djiboutian',
  //   'Comorian',
  // ];

  List<String> nationalities = [
    // Arab
    'Algerian', 'Bahraini', 'Comorian', 'Djiboutian', 'Egyptian', 'Emirati',
    'Iraqi', 'Jordanian', 'Kuwaiti', 'Lebanese', 'Libyan', 'Mauritanian',
    'Moroccan', 'Omani', 'Palestinian', 'Qatari', 'Saudi', 'Somali',
    'Sudanese', 'Tunisian', 'Yemeni',

    // Middle East / Asia
    'Afghan', 'Armenian', 'Azerbaijani', 'Bangladeshi', 'Chinese', 'Georgian',
    'Indian', 'Indonesian', 'Iranian', 'Japanese', 'Kazakh', 'Korean',
    'Kyrgyz', 'Laotian', 'Malaysian', 'Maldivian', 'Mongolian', 'Nepalese',
    'Pakistani', 'Filipino', 'Singaporean', 'Sri Lankan', 'Tajik', 'Thai',
    'Turkish', 'Turkmen', 'Uzbek', 'Vietnamese',

    // Europe
    'Albanian', 'Andorran', 'Austrian', 'Belarusian', 'Belgian', 'Bosnian',
    'British', 'Bulgarian', 'Croatian', 'Cypriot', 'Czech', 'Danish',
    'Dutch', 'Estonian', 'Finnish', 'French', 'German', 'Greek',
    'Hungarian', 'Icelandic', 'Irish', 'Italian', 'Latvian', 'Lithuanian',
    'Luxembourgish', 'Maltese', 'Moldovan', 'Monégasque', 'Montenegrin',
    'Norwegian', 'Polish', 'Portuguese', 'Romanian', 'Russian',
    'San Marinese', 'Serbian', 'Slovak', 'Slovenian', 'Spanish', 'Swedish',
    'Swiss', 'Ukrainian',

    // Africa
    'Angolan', 'Beninese', 'Botswanan', 'Burkinabé', 'Burundian',
    'Cameroonian', 'Cape Verdean', 'Central African', 'Chadian', 'Congolese',
    'Ivorian', 'Eritrean', 'Eswatini', 'Ethiopian', 'Gabonese', 'Gambian',
    'Ghanaian', 'Guinean', 'Kenyan', 'Lesotho', 'Liberian', 'Malagasy',
    'Malawian', 'Malian', 'Mauritian', 'Mozambican', 'Namibian', 'Nigerien',
    'Nigerian', 'Rwandan', 'Senegalese', 'Seychellois', 'Sierra Leonean',
    'South African', 'South Sudanese', 'Tanzanian', 'Togolese', 'Ugandan',
    'Zambian', 'Zimbabwean',

    // Americas
    'American', 'Argentinian', 'Barbadian', 'Belizean', 'Bolivian',
    'Brazilian', 'Canadian', 'Chilean', 'Colombian', 'Costa Rican', 'Cuban',
    'Dominican', 'Ecuadorian', 'Salvadoran', 'Guatemalan', 'Haitian',
    'Honduran', 'Jamaican', 'Mexican', 'Nicaraguan', 'Panamanian',
    'Paraguayan', 'Peruvian', 'Trinidadian', 'Uruguayan', 'Venezuelan',

    // Oceania
    'Australian', 'Fijian', 'New Zealander', 'Papua New Guinean', 'Samoan',
    'Tongan',

    // Other
    'Other',
  ];
  String ageValue = '5 Years';

  // List<String> ageList = ['5', for (int i = 4; i <= 100; i++) '$i'];
  List<String> ageList = List.generate(96, (index) {
    return '${(index + 5).toString()} Years';
  });

  double budgetValue = 0;
  List<String> motorWorldValue = [];
  final List<String> motorWorldList = PostFormConstants.motorWorldList;

  //fetch profile data like his fname, lname, phone ....
  // Future<void> fetchProfile() async {
  //   emit(ProfileLoading());
  //   try {
  //     // Simulate an API call or fetch from local storage
  //     await Future.delayed(Duration(seconds: 2)); // Replace with actual fetch logic
  //
  //     // Example: Replace with actual data fetching logic
  //     String profileName = 'John Doe'; // Replace with actual data
  //     emit(ProfileLoaded(profileName));
  //   } catch (e) {
  //     emit(ProfileError('Failed to fetch profile'));
  //   }
  // }

  void changeList() {}

  Future<void> updateProfile(String id) async {
    // Here you would typically perform business logic, like calling APIs,
    // updating local storage, etc.
    emit(ProfileLoading());
    try {
      // Validate that images exist (either new files or original images)
      final hasProfileImage =
          profileImageFile != null ||
          (originalImageLogo != null &&
              originalImageLogo!.isNotEmpty &&
              originalImageLogo != 'No Image');
      final hasCoverImage =
          coverImageFile != null ||
          (originalImageCover != null &&
              originalImageCover!.isNotEmpty &&
              originalImageCover != 'No Image');

      if (!hasProfileImage) {
        emit(ProfileError(errorMessage: 'Please add a profile image'));
        Constants.showToast(
          msg: 'Please add a profile image',
          gravity: ToastGravity.BOTTOM,
          color: Colors.red,
        );
        return;
      }

      if (!hasCoverImage) {
        emit(ProfileError(errorMessage: 'Please add a cover image'));
        Constants.showToast(
          msg: 'Please add a cover image',
          gravity: ToastGravity.BOTTOM,
          color: Colors.red,
        );
        return;
      }

      var headers = {
        ApiConstants.contentTypeTitle: ApiConstants.contentTypeBody,
        ApiConstants.tokenTitle: ApiConstants.tokenBody,
      };

      // Build FormData with conditional image uploads
      var data = FormData.fromMap({
        'City': cityValue,
        'CountryLife': city2Value,
        'FirstName': firstNameController.text,
        'FirstNameArabic': firstNameArController.text,
        'LastName': lastNameController.text,
        'Phonenumber': phone ?? '',
        'Username': userNameController.text,
        "Email": emailController.text,
        "GmailAccount": gmailAccountController.text,
        'WhatsAppNumber': whatsApp ?? '',
        'LastNameArabic': lastNameArController.text,
        "Nationality": selectedNationality,
        "Gender": genderValue,
        "Age": ageValue,
        'Budget': budgetValue.round().toString(),
        'MotorWorld': motorWorldValue.join(','),
      });

      // Add images - use new files if available, otherwise skip (API will keep original)
      // Note: If your API requires files, you may need to download original images first
      if (profileImageFile != null) {
        data.files.add(
          MapEntry(
            'ImageLogo',
            await MultipartFile.fromFile(profileImageFile!.path),
          ),
        );
      }
      // If profileImageFile is null but originalImageLogo exists, API should keep the original

      if (coverImageFile != null) {
        data.files.add(
          MapEntry(
            'ImageCover',
            await MultipartFile.fromFile(coverImageFile!.path),
          ),
        );
      }
      // If coverImageFile is null but originalImageCover exists, API should keep the original

      var dio = Dio();
      log("API Call=====>>> ");
      var response = await dio.put(
        '${ApiConstants.apiBaseUrl}${ApiConstants.updateFollowerProfile}/$uId',
        options: Options(method: 'PUT', headers: headers),
        data: data,
      );

      if (uId != null && response.statusCode == 200) {
        log("API statusCode=====>>> ${response.statusCode}");
        log("API Response=====>>> ${response.data}");
        // userModel =
        //     UserModel.fromJson(response.data); //sava data into user model
        // log(
        //     "Roles=====>>> ${userModel!.result!.roles!.first}"); //roles from user model
        emit(ProfileUpdated());
        Constants.showToast(
          msg: "Your profile is Updated",
          gravity: ToastGravity.BOTTOM,
          color: const Color(0xFFA57E62),
        );

        // CacheHelper.saveData(key: "uId", value: userModel!.result!.id);
        // CacheHelper.saveData(
        //     key: "Roles", value: userModel!.result!.roles!.first);
        // uId = CacheHelper.getData(key: "uId");
        // roles = CacheHelper.getData(key: "Roles");
      } else {
        emit(
          ProfileError(errorMessage: response.statusMessage ?? 'Unknown error'),
        );
        log(
          "API Response=====>>> ${response.statusMessage ?? 'Unknown error'}",
        );
      }
    } catch (e) {
      if (e is DioException) {
        if (e.response != null && e.response!.statusCode == 400) {
          // Handle the 400 error explicitly
          final responseData = e.response?.data;

          String errorMessage = 'Something went wrong';

          errorMessage =
              responseData['message']?.toString() ??
              responseData['messages']?.toString() ??
              responseData['error']?.toString() ??
              '';

          if (errorMessage.isEmpty || errorMessage == 'null') {
            errorMessage = 'Something went wrong';
          } else {
            errorMessage = e.message ?? 'Something went wrong';
          }

          log('API Response Error =====>>>>>> $responseData');
          log('Status Code =====>>>>>> ${e.response?.statusCode}');
          log('Response Data =====>>>>>> ${e.response?.data}');
          emit(ProfileError(errorMessage: errorMessage));
          Constants.showToast(
            msg: errorMessage,
            gravity: ToastGravity.BOTTOM,
            color: Colors.red,
          );
          log('API Response=====>>>>>> $errorMessage');
          emit(ProfileError(errorMessage: errorMessage));
          Constants.showToast(
            msg: errorMessage,
            gravity: ToastGravity.BOTTOM,
            color: Colors.red,
          );
        } else {
          // Handle other errors
          final errorMessage = e.message ?? 'Network error occurred';
          log('Error====>>>>>> $errorMessage');
          Constants.showToast(
            msg: "Email or user name is already used",
            gravity: ToastGravity.BOTTOM,
            color: Colors.red,
          );
          emit(ProfileError(errorMessage: errorMessage));
        }
      } else {
        // Handle other exceptions
        log('Error:=========>>>>>>> ${e.toString()}');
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
