import 'dart:developer';
import 'dart:io';

import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/cache_helper.dart';
import '../../../../../../../core/helpers/push_notifications.dart';
import '../../../../../../post/model/post_model.dart';
import '../../../../../../posts/variable/add&update.dart';
import '../preview_post_screen.dart';
import 'add_post_state.dart';

class AddPostCubit extends Cubit<AddPostState> {
  AddPostCubit() : super(AddPostInitial());

  static AddPostCubit? get(context) => BlocProvider.of(context);

  String? carMakeValue;
  void updatecarMakeValue(String? value) {
    carMakeValue = value;
    print("carMakeValue....cubit........${carMakeValue}");
  }

  String? carModelValue;
  void updatecarModelValue(String? value) {
    carModelValue = value;
    print("carModelValue....cubit........${carModelValue}");
  }

  String? carTrimValue;
  void updatecarTrimValue(String? value) {
    carTrimValue = value;
    print("carTrimValue....cubit........${carTrimValue}");
  }

  String? sellingPriceAsking;
  final List<String> SellingPricelist = ['Asking', 'Typing...'];

  void updatesellingPriceAsking(String? value) {
    sellingPriceAsking = value;
    print("...........sellingPriceAsking .........${sellingPriceAsking}");
    //emit(SellingPriceAskingUpdated());
  }

  String? sellingPriceValue;
  double? sellingPrice;

  void updateSellingPrice(String? value) {
    sellingPriceValue = value;
    sellingPrice = double.tryParse(sellingPriceValue ?? "0") ?? 0.0;
    print("...........sellingPrice .........${sellingPrice}");

    //emit(SellingPriceUpdated());
  }

  String? monthlyPriceAsking;
  final List<String> MonthlyPricelist = ['Asking', 'Typing...'];
  void updatemonthlyPriceAsking(String? value) {
    monthlyPriceAsking = value;
    print("...........monthlyPriceAsking .........${monthlyPriceAsking}");

    //emit(monthlyPriceAskingUpdated());
  }

  String? rentTypeValue;
  final List<String> rentTypelist = ['Monthly', 'Yearly', 'Weekly'];

  void updatrentTypeValue(String? value) {
    rentTypeValue = value;
    print("...........RentTypeValue .........${rentTypeValue}");
  }

  String? monthlyPriceValue;
  double? monthlyPrice;

  void updateMonthlyPrice(String? value) {
    monthlyPriceValue = value;
    monthlyPrice = double.tryParse(monthlyPriceValue ?? "0") ?? 0.0;
    print("...........monthlyPrice .........${monthlyPrice}");

    //emit(MonthlyPriceUpdated());
  }

  String? exportPriceAsking;
  final List<String> exportPricelist = ['Asking', 'Typing...'];
  void updateexportPriceAsking(String? value) {
    exportPriceAsking = value;
    print("...........exportPriceAsking .........${exportPriceAsking}");

    //emit(ExportPriceAskingUpdated());
  }

  String? ExportpriceValue;
  double? Exportprice;

  void updateExportPrice(String? value) {
    ExportpriceValue = value;
    Exportprice = double.tryParse(ExportpriceValue ?? "0") ?? 0.0;
    print("...........Exportprice .........${Exportprice}");

    //emit(ExportPriceediteUpdated());
  }

  final TextEditingController typingNumberController = TextEditingController();

  // File? imageFile1;
  // File? imageFile2;
  // File? imageFile3;
  // File? imageFile4;
  // File? imageFile5;
  // File? imageFile6;
  // File? imageFile7;
  // File? imageFile8;
  // File? imageFile9;
  // File? imageFile10;

  List<File?> imageFiles = List.filled(25, null);

  int? _mainCategoryIdd;
  int? _subCategoryIdd;

  List<String> primaryList = [
    'Nill',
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
  List<String> secondaryList = [
    'Nill',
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
  List<String> loseTypeList = [
    'Nill',
    'Drowned',
    'Burned',
    'Stored',
    'Accident',
    'Violations',
  ];
  List<String> y_n = ['Yes', 'No'];

  final List<String> carMakeList = [
    'BMW',
    'Bugatti',
    'Ferrari',
    'Mercedes-AMG',
    'Mercedes-Benz',
    'Renault',
    'Toyota',
    'Volvo',
    'Aston Martin',
    'Jaguar',
    'Land Rover',
    'Lamborghini',
    'McLaren',
    'Pagani',
    'Fiat',
    'Ford',
    'Tesla',
    'Nissan',
    'Honda',
    'Kia',
    'Hyundai',
    'Chevrolet',
    'Citroen',
    'Peugeot',
    'Renault Samsung',
    'Volkswagen',
    'Skoda',
    'Opel',
    'MG',
    'Chery',
    'Suzuki',
    'Jeep',
    'Alfa Romeo',
    'Bentley',
    'Bestune',
    'Changan',
    'DS',
    'Forthing',
    'GAC',
    'Geely',
    'GMC',
    'Haval',
    'Infiniti',
    'JAC',
    'Jetour',
    'Karry',
    'Lada',
    'Lexus',
    'Mazda',
    'Mini',
    'Porsche',
    'Rolls Royce',
    'Seat',
    'Soueast',
    'SsangYong',
    'Subaru',
    'Mitsubishi',
    'Audi',
    'BYD',
  ];

  final List<String> carModelList = [
    '3 Series',
    '5 Series',
    'X5',
    'X6',
    'Z4',
    'Camry',
    'Corolla',
    'Land Cruiser',
    'Prius',
    'Supra',
    'Accord',
    'Civic',
    'CR-V',
    'Pilot',
    'Fit',
    '328i',
    '530i',
    'X5',
    'X6',
    '7 series',
    '8 Series',
    'Clasic 4 Door',
    'Clasic Convertible',
    'GT',
    'V8 Vantage',
    'Aventador',
    'S63',
    'California',
    'Ironclad',
    'Archivio',
    'Le Mans',
    'Speedster',
    'White Spider',
    'Black Spider',
    'Red Sportbrake',
    'Blue Sportbrake',
    'Green Sportbrake',
    'Red GT2 RS',
    'Blue GT2 RS',
    'Black GT2 RS',
    "Red & White",
    'Red & Black',
    'Black & Red',
    'White & Blue',
    'Black & Silver',
    'Silver & Black',
    'Red & Gold',
    'Gold & Red',
    'Black & Gold',
    'Gold & Black',
    'Cabriolet',
    'Roadster',
    'Coupe',
    'Berlinetta',
    'Passageria',
  ];

  final List<String> carTrimList = [
    "Entry-level or affordable trims",
    'affordable trims',
    'mid-range trims',
    'high-end trims',
    'superior trums',
    "Mid-tier trims",
    "High-end, sporty",
    "Mechanical trimming",
    "Chemical trimming",
    "Electrical trimming",
    "Interior equipment changes",
  ];

  final List<String> modelYearList = [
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

  ///technical info
  String? fuelValue;
  final List<String> fuelList = ["Petrol", "Diesel", "Hybrid", "Electric"];

  void updatefuelValue(String? value) {
    fuelValue = value;
  }

  String? transmissionValue;
  final List<String> transmissionList = ["AT", "MT"];

  void updatetransmissionValue(String? value) {
    transmissionValue = value;
  }

  String? driveSystemValue;
  final List<String> driveSystemList = ["FWD", 'RWD', 'AWD', '2WD', '4WD'];
  void updatedriveSystemValue(String? value) {
    driveSystemValue = value;
  }

  // final List<String> littersList = [
  //   '0.5 L',
  //   '0.6 L',
  //   '0.7 L',
  //   '0.8 L',
  //   '0.9 L',
  //   '1.0 L',
  //   '2.0 L',
  //   '3.0 L',
  //   '4.0 L',
  //   '5.0 L',
  //   '6.0 L',
  //   '7.0 L',
  //   '8.0 L',
  //   '9.0 L',
  //   '10.0 L',
  //   '11.0 L',
  //   '12.0 L',
  //   '13.0 L',
  //   '14.0 L',
  // ];

  // final List<String> littersList = [
  //   for (double i = 0.5; i <= 14.0; i += 0.1)
  //     '${i.toStringAsFixed(1)} L'
  // ];

  String? littersValue;
  void updatelittersValue(String? value) {
    littersValue = value;
  }

  String? cylinderValue;
  final List<String> cylinderList = [
    'None',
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

  void updatecylinderValue(String? value) {
    cylinderValue = value;
  }

  String? engineAspiratedValue;
  final List<String> engineAspiratedList = [
    'Hybrid',
    'Turbo',
    'Twin-Turbo',
    'Turbocharged',
    'Supercharged',
    'Naturally',
  ];

  void updateengineAspiratedValue(String? value) {
    engineAspiratedValue = value;
  }

  String? kilometrestypeValue;
  String? kilometresValue;
  final List<String> kilometresList = ["Kms", "Mile"];

  void updatekilometresValue(String? value) {
    kilometresValue = value;
    //emit(EditPostDataInitialized());
  }

  String? zeroTypingValue;
  final List<String> zeroTypingList = ["Zero", "Typing"];

  ///specification info
  final List<String> specsTrimList = [
    "Full",
    "Mid",
    "Basic",
    "Edition",
    "Special",
    "Vip",
    "Business",
    "Limited",
    "BlackEdition",
  ];

  String? bodyTypeValue;
  final List<String> bodyTypeList = [
    "Grand Tourer",
    "Super Sport",
    "Classic Cars",
    "Micro",
    "Hatch",
    "Cuv",
    "Mpv",
    "Suv",
    "Pick",
    "Coupe",
    "Convertible",
    "Sedan",
    "Station",
    "Limousine",
    "Minivan",
    "Van",
    "Caravan",
    "Minibus",
    "Bus",
    "Ambulance",
    "Special Purpose",
    "Modified Cars",
    //"ATV",
    //"3 Wheels",
    //"UTV",
    //"Jet Water",
    //"Sigh Seeing",
    //"Golf Cart",
    //"Truck",
    //"Trailer",
    //"Equipment",
  ];

  void updateBodyType(String? newValue) {
    if (newValue == null || newValue.trim().isEmpty) {
      bodyTypeValue = null;
    } else if (bodyTypeList.contains(newValue)) {
      bodyTypeValue = newValue;
    } else {
      // يمكنك اختيار أول عنصر إذا لم توجد القيمة
      bodyTypeValue = bodyTypeList.first;
    }

    //emit(BodyTypeUpdated()); // ← إرسال الحالة الجديدة
  }

  void updateMotorWorld(String? value) {
    motorWorldValue = value;
    // emit(EditPostDataInitialized());
  }

  String? motorWorldValue;
  final motorWorldList = [
    'High performance Motors',
    'Old Motors',
    'Light and Medium Motors',
    'Commercial Motors',
    'Special Motors',
    'Modified & Custom Motors',
    // 'Terrain Motors',
    // 'Service Motors',
    // 'Heavy Motors'
  ];

  final List<String> carMakeOriginList = [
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

  final List<String> regionalSpecsList = [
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

  final List<String> carConditionList = ['New', 'Used', 'Damaged'];

  String? ConversationBodyValue;
  final List<String> ConversationBodyList = [
    'Full Body',
    'Interface',
    'Kit',
    'Front & Back interface',
    'Origin',
  ];

  void updateConversationBody(String? value) {
    ConversationBodyValue = value;
    // emit(EditPostmonthlyPriceAskingUpdated());
    //emit(EditPostDataInitialized());
  }

  final List<String> sunRoofList = ['SunRoof', 'Panorama', 'No Have'];

  final List<String> IntColorList = [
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

  final List<String> ExtColorList = [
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

  final List<String> doorsList = ['2', '3', '4', '5+'];

  final List<String> seatsList = ['2', '4', '5', '6', '7', '8', '8+'];

  final List<String> steeringSideList = ['Left-hand drive', 'Right-hand drive'];

  final String taxVatValue = 'Included (5%)';
  final List<String> taxVatList = [
    'Included (5%)',
    'Excluded (5%)',
    'Included (10%)',
    'Tax-Free',
    'Custom VAT',
    'Exempt from VAT',
  ];

  final List<String> warrantyList = [
    "UAE Agent Warranty",
    "Certified Warranty",
    "Seller Warranty Until Registration",
    "Seller Warranty Until Delivery",
  ];

  final String insuranceValue = 'No Insurance';
  final List<String> insuranceList = [
    'Comprehensive Insurance',
    'Third-Party Liability Insurance',
    'Fire and Theft Insurance',
    'Third-Party, Fire, and Theft Insurance',
    'No Insurance',
  ];

  final String MaintenanceValue = 'Oil Change';
  final List<String> MaintenanceList = [
    'Oil Change',
    'Tire Replacement',
    'Brake Service',
    'Engine Check',
    'Transmission Service',
    'Battery Replacement',
    'Suspension Repair',
    'Air Conditioning Service',
    'Routine Servicing',
  ];

  String? locationValue;
  final List<String> locationList = [
    "Dubai",
    "Sharjah",
    "Ajman",
    "RAK",
    "Fujairah",
    "Abu Dhabi",
    "UAQ",
    'Al Ain',
  ];
  void updatelocationValue(String? value) {
    locationValue = value;
    //emit(EditPostDataInitialized());
  }

  final List<String> sellingCountryList = [
    "Selling In UAE only",
    "Selling To Export only",
    "UAE & Export Selling",
  ];

  final List<String> PaymentMethodList = [
    'Cash Payment',
    'Bank Loan',
    'Personal Cheques',
    'Cash Payment & Bank Loan',
  ];

  // final phoneController = TextEditingController();
  // final whatsAppController = TextEditingController();
  // final kmOrMileController = TextEditingController();
  // final modelYearController = TextEditingController();
  // final fuelValueController = TextEditingController();
  // final transmissionValueController = TextEditingController();
  // final driveSystemValueController = TextEditingController();
  // final littersValueController = TextEditingController();
  // final cylinderValueController = TextEditingController();
  // final engineAspiratedValueController = TextEditingController();
  // final kilometresValueController = TextEditingController();
  // final zeroTypingValueController = TextEditingController();
  // final carConditionValueController = TextEditingController();
  // final carMakeOriginValueController = TextEditingController();
  // final regionalSpecsValueController = TextEditingController();
  // final bodyTypeValueController = TextEditingController();
  // final specsTrimValueController = TextEditingController();
  // final IntColorValueController = TextEditingController();
  // final ExtColorValueController = TextEditingController();
  // final steeringSideValueController = TextEditingController();
  // final doorsValueController = TextEditingController();
  // final seatsValueController = TextEditingController();
  // final sunRoofValueController = TextEditingController();
  // final conversationBodyValueController = TextEditingController();
  // final motorWorldValueController = TextEditingController();
  // final warrantyValueController = TextEditingController();
  // final sellingCountryValueController = TextEditingController();
  // final paymentMethodValueController = TextEditingController();
  // final locationValueController = TextEditingController();
  // final cat1Controller = TextEditingController();
  // final cat2Controller = TextEditingController();
  // final sellingPriceAskingController = TextEditingController();
  // final monthlyPriceAskingController = TextEditingController();

  final String cat1 = 'sell';
  final List<String> cat1_list = ['sell', 'auction', 'swap'];

  final String cat2 = 'new';
  final List<String> cat2_list = ['new', 'damaged', 'used'];
  Post collectPostData() {
    final isDamage = carConditionValue == "Damage";
    final isRent = profileBusinessCity == "Rental";
    final isExport =
        exportToValue != null &&
        exportToValue!.isNotEmpty &&
        priceForExportValue != null;

    print("carMakeValue: $carMakeValue");
    print("carModelValue: $carModelValue");
    print("carTrimValue: $carTrimValue");

    return Post(
      user: User(
        // Optional: لعرض اسم المستخدم في المعاينة
        id: uId,
        userName: CacheHelper.getData(key: "userName"),
        imageLogo:
            (CacheHelper.getData(key: "imageLogo") ??
                    GlobalCacheHelper.getData('imageLogo'))
                ?.toString(),
        businessGate: profileBusinessGate,
        businessCity: profileBusinessCity,
      ),
      post: Post_info(
        mainCategoryId: _mainCategoryIdd,
        subCategoryId: _subCategoryIdd,
        images: imageFiles
            .map((f) => f?.path ?? "")
            .where((path) => path.isNotEmpty)
            .toList(),
        countView: 10000,
        carMake: carMakeValue,
        carModel: carModelValue,
        carTrim: carTrimValue,
        modelYear: double.tryParse(modelYearValue ?? "0"),
        fuel: fuelValue,
        transmission: transmissionValue,
        driveSystem: driveSystemValue,
        litters: littersValue,
        cylinder: cylinderValue,
        engineAspirated: engineAspiratedValue,
        millageKm: kilometresValue,
        // millageMill: carConditionValue == "New" ? 0.0 : double.tryParse(kmOrMileController?.text ?? "0"),
        millageMill: carConditionValue == "New"
            ? 0.0
            : (kmOrMileController?.text.trim().isEmpty ?? true)
            ? throw Exception("Please enter a valid number for mileage.")
            : (kmOrMileController?.text.trim().toLowerCase() == "zero"
                  ? 0.0
                  : double.tryParse(kmOrMileController!.text) ?? 0.0),
        createdAt: DateTime.now().toIso8601String(),
        carmakeOrigin: carMakeOriginValue ?? "Rent",
        regionalSpecs: regionalSpecsValue ?? "Rent",
        bodyCategory: bodyTypeValue,
        specsTrim: specsTrimValue ?? "Rent",
        extColor: ExtColorValue,
        intColor: IntColorValue,
        steeringSide: steeringSideValue ?? "Rent",
        doors: doorsValue,
        seats: seatsValue,
        sunRoof: sunRoofValue,
        conversionBody: ConversationBodyValue,
        motorWord: motorWorldValue,
        mobile: phoneController?.text,
        whatsapp: whatsAppController?.text,
        location: locationValue,

        businessGate: profileBusinessGate,
        conditionMotor: carConditionValue,

        isDamage: isDamage,
        damage: isDamage
            ? Damage(
                primaryDamage: primaryValues,
                secondaryDamage: secondaryValue,
                lossType: loseTypeValue,
                sale: saleValue,
                keys: keysValue,
                start: startValue,
                currentBid: sellingPriceAsking == "Typing..."
                    ? sellingPrice.toString()
                    : "0",
                asking: sellingPriceAsking,
                typingNumder: sellingPriceAsking == "Typing..."
                    ? sellingPrice
                    : 0.0,
              )
            : null,

        usedAndNew: !isDamage
            ? UsedAndNew(
                warranty: warrantyValue,
                sellingUAEOnly: sellingCountryValue,
                paymentMethod: paymentMethodValue,
                sellingPriceasking: sellingPriceAsking,
                sellingPriceNumber: sellingPriceAsking == "Typing..."
                    ? sellingPrice
                    : 0.0,
                monthlyPriceasking: monthlyPriceAsking,
                monthlyPriceNumder: monthlyPriceAsking == "Typing..."
                    ? monthlyPrice
                    : 0.0,
              )
            : null,

        auctionUsed:
            (profileBusinessGate == "Auction" && carConditionValue == "Used")
            ? AuctionUsed(sale: saleValue, keys: keysValue, start: startValue)
            : null,

        isRent: isRent,
        rentType: isRent ? [rentTypeValue ?? ""] : null,
        isExport: isExport,
        exportTo: isExport ? exportToValue : null,
        priceForExport: isExport
            ? double.tryParse(ExportpriceValue ?? "0") ?? 0.0
            : null,
      ),
    );
  }

  bool validateImages() {
    int imageCount = imageFiles.where((file) => file != null).length;
    return imageCount >= 3;
  }

  Dio dio = Dio();

  Future uploadPost({
    required int catId,
    required int mainCategoryId,
    required BuildContext context,
  }) async {
    emit(AddPostLoadingState());
    carConditionValue ??= "New";
    _mainCategoryIdd = mainCategoryId;
    _subCategoryIdd = catId;

    String millageMill;
    if (carConditionValue == "New") {
      millageMill = "0"; // Set to "0" for new cars
    } else if (kmOrMileController!.text.isEmpty) {
      // Handle empty input for used/damaged cars
      emit(
        AddPostErrorState(
          errorMessage: "Please enter a valid number for mileage.",
        ),
      );
      return;
    } else if (kmOrMileController!.text == "Zero") {
      // Convert "Zero" to "0" for the API
      millageMill = "0";
    } else {
      // Use the entered value
      millageMill = kmOrMileController!.text;
    }

    String carMakeOrigin = carMakeOriginValue ?? "Rent";
    String regionalSpecs = regionalSpecsValue ?? "Rent";

    // Ensure default value for MillageKm (kilometresValue)
    print("..............SellingPriceAsking: $sellingPriceAsking");
    print("SellingPriceNumber: ${sellingPriceNumberController?.text}");
    print("sellingPrice: $sellingPrice");
    print("monthlyPrice: $monthlyPrice");

    // 3. Handle export-related fields before formData
    final isExport =
        exportToValue != null &&
        exportToValue!.isNotEmpty &&
        priceForExportValue != null;

    final exportTo = isExport ? exportToValue : null;

    final exportPrice = isExport
        ? double.tryParse(ExportpriceValue!) ?? 0.0
        : null;
    double currentBid = double.tryParse(sellingPriceValue ?? "0") ?? 0.0;

    final isDamage = carConditionValue == "Damage";
    final primaryDamage = isDamage ? primaryValues : null;
    final secondaryDamage = isDamage ? secondaryValue : null;

    final _isrental = profileBusinessCity == "Rental";

    List<MultipartFile> imageMultiParts = [];
    for (var file in imageFiles) {
      if (file != null && file.existsSync()) {
        try {
          imageMultiParts.add(await MultipartFile.fromFile(file.path));
        } catch (e) {
          print("❌ Error creating multipart file for ${file.path}: $e");
          // Skip this file and continue with others
        }
      }
    }

    print("..carMakeValue.....cubit........${carMakeValue}");
    print("..carModelValue.....cubit........${carModelValue}");
    print("..carTrimValue.....cubit........${carTrimValue}");

    var formData = FormData.fromMap({
      'Images': imageMultiParts,
      'CarMake': carMakeValue,
      'CarModel': carModelValue,
      'CarTrim': carTrimValue,
      'ModelYear': modelYearValue,
      'Fuel': fuelValue,
      'Transmission': transmissionValue,
      'DriveSystem': driveSystemValue,
      'Litters': littersValue,
      'Cylinder': cylinderValue,
      'EngineAspirated': engineAspiratedValue,
      'MillageKm': kilometresValue ?? "Km",
      'MillageMill': millageMill,
      'CarmakeOrigin': carMakeOrigin,
      'RegionalSpecs': regionalSpecs,
      'BodyCategory': bodyType,
      'SpecsTrim': specsTrimValue ?? "Rent",
      'ExtColor': ExtColorValue,
      'IntColor': IntColorValue,
      'SteeringSide': steeringSideValue ?? "Rent",
      'Doors': doorsValue,
      'Seats': seatsValue,
      'SunRoof': sunRoofValue,
      'ConversionBody': ConversationBodyValue,
      'MotorWord': motorWorldValue,
      'Warranty': warrantyValue ?? "Rent",
      'SellingUAEOnly': sellingCountryValue ?? "Rent",
      'PaymentMethod': paymentMethodValue ?? "Rent",
      // 'SellingPriceNumber': sellingPrice,
      // 'SellingPriceasking': sellingPriceAsking,
      // 'MonthlyPriceNumder': monthlyPrice,
      // 'MonthlyPriceasking': monthlyPriceAsking,
      'SellingPriceNumber': sellingPriceAsking == "Typing..."
          ? sellingPrice
          : 0.0,
      'SellingPriceasking': sellingPriceAsking,
      'MonthlyPriceNumder': monthlyPriceAsking == "Typing..."
          ? monthlyPrice
          : 0.0,
      'MonthlyPriceasking': monthlyPriceAsking,
      'Mobile': GlobalCacheHelper.getData('phone') ?? phoneController?.text,
      'Whatsapp':
          GlobalCacheHelper.getData('whatsApp') ?? whatsAppController?.text,
      'Location': locationValue,
      'BusinessGate': profileBusinessGate,
      'ConditionMotor': carConditionValue,
      'IsDamage': isDamage,
      'PrimaryDamage': primaryDamage,
      'SecondaryDamage': secondaryDamage,
      'LossType': loseTypeValue,
      'Sale': saleValue,
      'Keys': keysValue,
      'Start': startValue,
      'CurrentBid': sellingPriceAsking == "Typing..." ? sellingPrice : 0.0,
      'Asking': sellingPriceAsking,
      'TypingNumder': sellingPriceAsking == "Typing..." ? sellingPrice : 0.0,
      'IsExport': isExport == null ? false : isExport,
      'ExportTo': exportToValue,
      'PriceForExport': exportPriceAsking == "Typing..." ? Exportprice : 0.0,
      'MainCategoryId': mainCategoryId,
      'SubCategoryId': catId,
      'IsRent': _isrental,
      'RentType': rentTypeValue,
      'RentTime': null,
    });

    print("FormData being sent:");
    formData.fields.forEach((field) {
      print('${field.key}: ${field.value}');
    });
    print("FormData being sent: $uId");

    await dio
        .post(
          '${ApiConstants.apiBaseUrl}${ApiConstants.addPost}',
          queryParameters: {'Userid': uId},
          data: formData,
        )
        .then((v) async {
          print(".................v.statusCode.........${v.statusCode}");
          print(".................v.data.........${v.data}");
          if (v.statusCode == 200) {
            await sendNotify(
              "New Post Added",
              "${CacheHelper.getData(key: "userName")} added a new post",
            );

            logger.i("Api Request is Done Successfully");
            logger.w(v.data['message']);

            emit(AddPostSuccessState());
            final data = collectPostData();
            print('.................Collected data: $data');

            // Future.delayed(Duration(milliseconds: 100), () {
            //   Navigator.pushReplacement(
            //     context,
            //     MaterialPageRoute(builder: (_) => PreviewPostScreen(postDetails: collectPostData())),
            //   );
            // });
          } else if (v.statusCode == 500) {
            // ✅ إذا كان خطأ 500، قد يكون الـ Post تم إضافته بالفعل
            // نتعامل معه كنجاح لأن المستخدم قال أن الـ Post يتم إضافته
            logger.w(
              '⚠️ Server returned 500, but Post might have been added successfully',
            );
            logger.w('Response Data: ${v.data}');
            await sendNotify(
              "New Post Added",
              "${CacheHelper.getData(key: "userName")} added a new post",
            );
            emit(AddPostSuccessState());
            final data = collectPostData();
            print('.................Collected data: $data');
          } else {
            logger.w(v.statusCode.toString());
            emit(AddPostErrorState(errorMessage: v.statusCode.toString()));
          }
        })
        .catchError((e, stactrace) {
          if (e is DioException) {
            print(
              ".........add post catch error..........${e.response?.statusCode}",
            );
            print(
              ".........add post catch error...........${e.response?.data}",
            );
            if (e.response?.statusCode == 400) {
              // Backend sometimes returns a plain string (e.g. "SubCategory not found.")
              // so we must not index into it as a Map.
              logger.w(e.response!.data.toString());
              final msg = e.response!.data?.toString() ?? 'Bad Request';
              logger.w('API Response[400] add post ==>> $msg');

              emit(AddPostErrorState(errorMessage: msg));
            } else if (e.response?.statusCode == 500) {
              // ✅ إذا كان خطأ 500، قد يكون الـ Post تم إضافته بالفعل
              // نتعامل معه كنجاح لأن المستخدم قال أن الـ Post يتم إضافته
              logger.w(
                '⚠️ Server returned 500, but Post might have been added successfully',
              );
              logger.w('Response Data: ${e.response?.data}');
              logger.w('Dio StackTrace: $stactrace');
              sendNotify(
                "New Post Added",
                "${CacheHelper.getData(key: "userName")} added a new post",
              ).then((_) {
                emit(AddPostSuccessState());
                final data = collectPostData();
                print('.................Collected data: $data');
              });
            } else {
              logger.e('Dio StackTrace: add post $stactrace');
              logger.e("API Failed Upload Post add post${e.toString()}");

              // ✅ Safe way to get error message
              String errorMessage = "Server error";
              try {
                if (e.response?.data is Map<String, dynamic>) {
                  errorMessage =
                      e.response!.data['message'] ??
                      e.response!.data['error'] ??
                      e.response!.data['Messages'] ??
                      e.response!.statusMessage ??
                      "Server error";
                } else if (e.response?.data is String) {
                  errorMessage = e.response!.data as String;
                } else if (e.response?.data != null) {
                  errorMessage = e.response!.data.toString();
                } else {
                  errorMessage = e.response?.statusMessage ?? "Server error";
                }
              } catch (parseError) {
                logger.e("Error parsing response: add post $parseError");
                print(
                  ".........add post catch error...........parseError.........$parseError",
                );
                errorMessage = e.response?.statusMessage ?? "Server error";
              }

              emit(AddPostErrorState(errorMessage: errorMessage));
            }
          } else {
            logger.e('stackTrace: $stactrace');
            print(
              ".........add post catch error...........stackTrace.........$stactrace",
            );
            logger.e("API Failed Upload Post${e.toString()}");
            emit(AddPostErrorState(errorMessage: e.toString()));
          }
        });
  }

  void resetLocalVariables() {
    print(
      "...............................................reset local complete",
    );
    // Reset image files
    // imageFile1 = null;
    // imageFile2 = null;
    // imageFile3 = null;
    // imageFile4 = null;
    // imageFile5 = null;
    // imageFile6 = null;
    // imageFile7 = null;
    // imageFile8 = null;
    // imageFile9 = null;
    // imageFile10 = null;
    imageFiles = List.filled(25, null);

    // Reset price-related variables
    sellingPriceAsking = null;
    sellingPriceValue = null;
    sellingPrice = 0.0;

    monthlyPriceAsking = null;
    monthlyPriceValue = null;
    monthlyPrice = 0.0;

    exportPriceAsking = null;
    ExportpriceValue = null;
    Exportprice = 0.0;

    // Reset mileage/kilometers
    kilometresValue = null;

    // Reset body conversion and motor world
    ConversationBodyValue = null;
    motorWorldValue = null;

    // Reset location
    locationValue = null;

    // Reset typing number controller
    typingNumberController.clear();
  }
}

class PostPreview {
  List<String> images;
  String carMake;
  String carModel;
  String carTrim;
  String modelYear;
  String fuel;
  String transmission;
  String driveSystem;
  String litters;
  String cylinder;
  String engineAspirated;
  String millageKm;
  int millageMill;
  String carMakeOrigin;
  String regionalSpecs;
  String bodyCategory;
  String specsTrim;
  String extColor;
  String intColor;
  String steeringSide;
  String doors;
  String seats;
  String sunRoof;
  String conversionBody;
  String motorWord;
  String warranty;
  String sellingUAEOnly;
  String paymentMethod;
  int sellingPriceNumber;
  String sellingPriceAsking;
  int monthlyPriceNumber;
  String monthlyPriceAsking;
  String mobile;
  String whatsapp;
  String location;
  String category1;
  String category2;

  PostPreview({
    required this.images,
    required this.carMake,
    required this.carModel,
    required this.carTrim,
    required this.modelYear,
    required this.fuel,
    required this.transmission,
    required this.driveSystem,
    required this.litters,
    required this.cylinder,
    required this.engineAspirated,
    required this.millageKm,
    required this.millageMill,
    required this.carMakeOrigin,
    required this.regionalSpecs,
    required this.bodyCategory,
    required this.specsTrim,
    required this.extColor,
    required this.intColor,
    required this.steeringSide,
    required this.doors,
    required this.seats,
    required this.sunRoof,
    required this.conversionBody,
    required this.motorWord,
    required this.warranty,
    required this.sellingUAEOnly,
    required this.paymentMethod,
    required this.sellingPriceNumber,
    required this.sellingPriceAsking,
    required this.monthlyPriceNumber,
    required this.monthlyPriceAsking,
    required this.mobile,
    required this.whatsapp,
    required this.location,
    required this.category1,
    required this.category2,
  });
}

/// carMakeValue
// /selectedCarModel
// /_selectedCarTrim
///carModelValue
///modelYearValue
///fuelValue
///transmissionValue
///driveSystemValue
///littersValue
///cylinderValue
///engineAspiratedValue
///carConditionValue
///kilometresValue
///zeroTypingList
///kmOrMileController numper of Kilos+
///carMakeOriginValue
///regionalSpecsValue
///motorWorldValueController
///  bodyTypeController.text
///specsTrimValue
///IntColorValue
///ExtColorValue
///steeringSideValue
///doorsValue
///seatsValue
///sunRoofValue
///ConversationBodyValue
///warrantyValue
///sellingCountryValue
///loseTypeValue
///startValue
///saleValue
///keysValue
///sellingPriceNumberController
///primaryValues
///secondaryValue
///loseTypeValue
///startValue
///saleValue
///keysValue
///sellingPriceNumberController
///sellingCountryValue
///PaymentMethodValue
///sellingPriceNumberController
///


//   var headers = {
//     ApiConstants.tokenTitle: ApiConstants.tokenBody,
//     ApiConstants.contentTypeTitle: ApiConstants.contentTypeBody
//   };
//   print("Api Call Edit-post===??? ");
//   var dio = Dio();
//   var response = await dio.request(
//       '${ApiConstants.apiBaseUrl}${ApiConstants
//           .editPost}?id=$id&userId=$uId',
//       options: Options(
//         method: 'PUT',
//         headers: headers,
//
//       ),
//       data: formData
//   );
//
//   if (response.statusCode == 200) {
//     print("API Success statusCode======>>>>${response.statusCode}");
//     print("API Success Upload Post======>>>>${response.data}");
//     emit(EditPostSuccessState());
//   }
//   else {
//     print("API Failed Upload Post======>>>>${response.statusCode}");
//     print("Error Data: ${response.data}");
//     print("Error Message: ${response.statusMessage}");
//     print(response.statusMessage);
//   }
// }
// catch (e) {
//   if (e is DioException) {
//     // Handle Dio-specific exceptions
//     print("API Failed Upload Post====${e.toString()}");
//
//     if (e.response != null) {
//       // Print the server's error message
//       print("Error Response Data: ${e.response!.data}");
//       print("Error Status Code: ${e.response!.statusCode}");
//       print("Error Headers: ${e.response!.headers}");
//       print("Error Message: ${e.response!.statusMessage}");
//
//       // Emit error state with server message if available
//       emit(EditPostErrorState(
//         errorMessage: e.response!.data['message'] ??
//             "An unknown server error occurred",
//       ));
//     } else {
//       // No response received
//       print("No response received. Error type: ${e.type}");
//       emit(EditPostErrorState(
//         errorMessage: "Network or server error: ${e.message}",
//       ));
//     }
//   } else {
//     // Handle non-Dio exceptions
//     print("Unknown error: ${e.toString()}");
//     emit(EditPostErrorState(
//         errorMessage: "Unexpected error: ${e.toString()}"));
//   }
// }