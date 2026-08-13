import 'dart:io';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/GeneralService/Countries_service.dart';
import '../../../../core/cache_helper.dart';
import '../../../../core/shared_constants.dart';
import '../../../post_plate_jobs_form/data/post_form_constants.dart';
import '../../login/model/UserModel.dart';

part 'register_state.dart';

class RegisterCubits extends Cubit<RegisterStates> {
  RegisterCubits() : super(RegisterInitial());

  static RegisterCubits get(context) => BlocProvider.of(context);

  final formKey = GlobalKey<FormState>();

  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController userNameController = TextEditingController();
  TextEditingController phoneNumberController = TextEditingController();
  TextEditingController whatsNumberController = TextEditingController();
  TextEditingController emailController = TextEditingController();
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
  String? cityValue;
  String? city2Value;

  List<String> countryList = [];
  List<String> cityList = [];
  List<CountryState> _allCountries = [];

  /// Budget (AED base value, sent as-is in the Budget key)
  double budgetValue = 0;

  /// MotorWorld multi-select — values must match PostFormConstants.motorWorldList exactly
  List<String> motorWorldValue1 = [];
  List<String> motorWorldList1 = PostFormConstants.motorWorldList;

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

      emit(RegisterCountriesLoaded());
    } catch (e) {
      emit(RegisterFollowerFailedState(errorMessage: e.toString()));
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

    emit(RegisterStatesLoaded());
  }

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
  String genderValue = 'Male';
  List<String> genderList = ['Male', 'Female'];
  String? selectedNationality;
  List<String> nationalities = [
    // Arab
    'Algerian',
    'Bahraini',
    'Comorian',
    'Djiboutian',
    'Egyptian',
    'Emirati',
    'Iraqi',
    'Jordanian',
    'Kuwaiti',
    'Lebanese',
    'Libyan',
    'Mauritanian',
    'Moroccan',
    'Omani',
    'Palestinian',
    'Qatari',
    'Saudi',
    'Somali',
    'Sudanese',
    'Syrian',
    'Tunisian',
    'Yemeni',

    // Middle East / Asia
    'Afghan',
    'Armenian',
    'Azerbaijani',
    'Bangladeshi',
    'Chinese',
    'Georgian',
    'Indian',
    'Indonesian',
    'Iranian',
    'Japanese',
    'Kazakh',
    'Korean',
    'Kyrgyz',
    'Laotian',
    'Malaysian',
    'Maldivian',
    'Mongolian',
    'Nepalese',
    'Pakistani',
    'Filipino',
    'Singaporean',
    'Sri Lankan',
    'Tajik',
    'Thai',
    'Turkish',
    'Turkmen',
    'Uzbek',
    'Vietnamese',

    // Europe
    'Albanian',
    'Andorran',
    'Austrian',
    'Belarusian',
    'Belgian',
    'Bosnian',
    'British',
    'Bulgarian',
    'Croatian',
    'Cypriot',
    'Czech',
    'Danish',
    'Dutch',
    'Estonian',
    'Finnish',
    'French',
    'German',
    'Greek',
    'Hungarian',
    'Icelandic',
    'Irish',
    'Italian',
    'Latvian',
    'Lithuanian',
    'Luxembourgish',
    'Maltese',
    'Moldovan',
    'Monégasque',
    'Montenegrin',
    'Norwegian',
    'Polish',
    'Portuguese',
    'Romanian',
    'Russian',
    'San Marinese',
    'Serbian',
    'Slovak',
    'Slovenian',
    'Spanish',
    'Swedish',
    'Swiss',
    'Ukrainian',

    // Africa
    'Angolan',
    'Beninese',
    'Botswanan',
    'Burkinabé',
    'Burundian',
    'Cameroonian',
    'Cape Verdean',
    'Central African',
    'Chadian',
    'Congolese',
    'Ivorian',
    'Eritrean',
    'Eswatini',
    'Ethiopian',
    'Gabonese',
    'Gambian',
    'Ghanaian',
    'Guinean',
    'Kenyan',
    'Lesotho',
    'Liberian',
    'Malagasy',
    'Malawian',
    'Malian',
    'Mauritian',
    'Mozambican',
    'Namibian',
    'Nigerien',
    'Nigerian',
    'Rwandan',
    'Senegalese',
    'Seychellois',
    'Sierra Leonean',
    'South African',
    'South Sudanese',
    'Tanzanian',
    'Togolese',
    'Ugandan',
    'Zambian',
    'Zimbabwean',

    // Americas
    'American',
    'Argentinian',
    'Barbadian',
    'Belizean',
    'Bolivian',
    'Brazilian',
    'Canadian',
    'Chilean',
    'Colombian',
    'Costa Rican',
    'Cuban',
    'Dominican',
    'Ecuadorian',
    'Salvadoran',
    'Guatemalan',
    'Haitian',
    'Honduran',
    'Jamaican',
    'Mexican',
    'Nicaraguan',
    'Panamanian',
    'Paraguayan',
    'Peruvian',
    'Trinidadian',
    'Uruguayan',
    'Venezuelan',

    // Oceania
    'Australian',
    'Fijian',
    'New Zealander',
    'Papua New Guinean',
    'Samoan',
    'Tongan',

    // Other
    'Other',
  ];
  String ageValue = '5 Years';

  // List<String> ageList = ['5', for (int i = 4; i <= 100; i++) '$i'];
  List<String> ageList = List.generate(96, (index) {
    return '${(index + 5).toString()} Years';
  });
  String? userType;

  void changeList() {}

  UserModel? userModel;
  Result? result;
  final gmailAcount = CacheHelper.getData(key: 'gmail') ?? 'gmail.com';

  Future<void> registerFollower(BuildContext context) async {
    var prefs = await SharedPreferences.getInstance();
    emit(RegisterFollowerLoadingState());
    print('....................gmail in follower ${gmailAcount}');
    try {
      final firstName = firstNameController.text.isNotEmpty
          ? firstNameController.text
          : '';
      final firstNameArabic = firstNameArController.text.isNotEmpty
          ? firstNameArController.text
          : '';
      final lastName = lastNameController.text.isNotEmpty
          ? lastNameController.text
          : '';
      final lastNameArabic = lastNameArController.text.isNotEmpty
          ? lastNameArController.text
          : '';
      String usernameText = userNameController.text.trim();
      if (usernameText.contains('@gmail.com')) {
        usernameText = usernameText.replaceAll('@gmail.com', '');
      }
      final username = usernameText.isNotEmpty
          ? usernameText
          : 'defaultUsername';
      final email = emailController.text.isNotEmpty ? emailController.text : '';
      final password = passwordController.text.isNotEmpty
          ? passwordController.text
          : '';
      final cityVal = cityValue ?? 'DefaultCity';
      final city2Val = city2Value ?? 'DefaultCity2';
      final nationality = selectedNationality ?? 'DefaultNationality';
      final age = ageValue.isNotEmpty ? ageValue : '18';
      final gender = genderValue.isNotEmpty ? genderValue : 'Other';
      final phoneNum = phone ?? "";

      final whatsappNum = whatsApp ?? GlobalCacheHelper.getData('whatsApp');
      print("");

      var headers = {
        ApiConstants.contentTypeTitle: ApiConstants.contentTypeBody,
        ApiConstants.tokenTitle: ApiConstants.tokenBody,
      };
      print("....................form gmail in follower ${gmailAcount}");

      FormData data = FormData();

      data.fields.addAll([
        MapEntry('Email', email),
        MapEntry('GmailAccount', gmailAcount),
        MapEntry('FirstName', firstName),
        MapEntry('FirstNameArabic', firstNameArabic),
        MapEntry('LastNameArabic', lastNameArabic),
        MapEntry('LastName', lastName),
        MapEntry('Password', password),
        MapEntry('Phonenumber', phoneNum),
        MapEntry('Username', username),
        MapEntry("Nationality", nationality),
        MapEntry("Gender", gender),
        MapEntry("Age", age),
        MapEntry('WhatsAppNumber', whatsappNum),
        MapEntry('City', cityVal),
        MapEntry('CountryLife', city2Val),
        MapEntry('Budget', budgetValue.round().toString()),
        MapEntry('MotorWorld', motorWorldValue1.join(',')),
        MapEntry('UsersType', 'Follower'),
        MapEntry('DateTime', DateTime.now().toString()),
        // باقي القيم الثابتة
        MapEntry('TradName', 'dd'),
        MapEntry('longitude', '30'),
        MapEntry('latitude', '30'),
        MapEntry('SubscriberType', 'dd'),
        MapEntry('BusinessCity', 'dd'),
        MapEntry('BusinessZone', 'dd'),
        MapEntry('BusinessGate', 'dd'),
        MapEntry('BusinessActivity', 'dd'),
        MapEntry('OtherBusinessActivity', 'dd'),
        MapEntry('MotorGate', 'dd'), MapEntry('About', 'dd'),
        MapEntry('ShopOn', '00'),
        MapEntry('ImageID', ''),
        MapEntry('ImageLicense', ''),
        MapEntry('ImageContract', ''),
        MapEntry('ImageReceipt', ''),
      ]);

      // الصور
      data.files.add(
        MapEntry(
          'ImageLogo',
          profileImageFile != null
              ? await MultipartFile.fromFile(
                  profileImageFile!.path,
                  filename: 'profile.jpg',
                )
              : await MultipartFile.fromBytes([], filename: 'empty.jpg'),
        ),
      );

      data.files.add(
        MapEntry(
          'ImageCover',
          coverImageFile != null
              ? await MultipartFile.fromFile(
                  coverImageFile!.path,
                  filename: 'cover.jpg',
                )
              : await MultipartFile.fromBytes([], filename: 'empty.jpg'),
        ),
      );

      var dio = Dio();
      var response = await dio.request(
        '${ApiConstants.apiBaseUrl}${ApiConstants.registerFollower}',
        options: Options(method: 'POST', headers: headers),
        data: data,
      );

      if (response.statusCode == 200) {
        userModel = UserModel.fromJson(response.data);
        if (userModel!.result!.roles!.first == 'User') {
          // final userData = userModel!.result!;
          // AppCubit.get(context).saveUserData(
          //   uId: userData.id!,
          //   roles: userData.roles!.first,
          //   userToken: userData.token!,
          //   userName: userData.username ?? "Follower",
          //   profileType: "follower",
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
          emit(RegisterFollowerSuccessState());
          Constants.showToast(
            msg: "Registration successful. Redirecting to confirmation page...",
            gravity: ToastGravity.BOTTOM,
            color: Colors.green,
          );
        }
        //  AppCubit.get(context).checkUserStatus();
      } else {
        final errorMessage = response.statusMessage ?? 'Unknown error occurred';
        emit(RegisterFollowerFailedState(errorMessage: errorMessage));
      }
    } catch (e) {
      final errorMessage = e is DioException && e.response?.data is Map
          ? e.response!.data['messages'].toString()
          : e.toString();
      emit(RegisterFollowerFailedState(errorMessage: errorMessage));
      Constants.showToast(
        msg: errorMessage,
        gravity: ToastGravity.BOTTOM,
        color: Colors.red,
      );
    }
  }

  ///register subscriber
  final String businessCityValue = "Trade";
  final businessCityList = [
    "Trade",
    "Rental",
    "Professional",
    "Service",
    "Industerial",
    "Import",
    "Export",
    "Deals",
    "Investment",
    // "jobs",
    "Marketing",
  ];

  final String businessZoneValue = "دبي";
  final businessZoneList = [
    "دبي",
    "الشارقة",
    "عجمان",
    "رأس الخيمة",
    "الفجيره",
    "أبوظبي",
    "أم القيوين",
  ];

  final String businessActivityValue = "new";
  final businessActivityList = [
    "new",
    "used",
    "damaged",
    "new&used",
    "new&damaged",
    "used&damaged",
  ];

  final String businessGateValue = "sell";
  final businessGateList = [
    "Sell",
    "auction",
    // "swap",
  ];

  final String otherBusinessActivityValue = "local";
  final otherBusinessActivityList = ["local", "export", "local & export"];

  final String motorWorldValue = "دبي";
  final motorWorldList = [
    "دبي",
    "الشارقة",
    "عجمان",
    "رأس الخيمة",
    "الفجيره",
    "أبوظبي",
    "أم القيوين",
  ];
}
