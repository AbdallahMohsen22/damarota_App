import 'dart:io';
import 'dart:typed_data';
import 'package:damarota_new/core/cache_helper.dart';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../post/model/post_model.dart';
import '../../posts/variable/add&update.dart';
import 'edit_post_stste.dart';

class EditPostCubit extends Cubit<EditPostState> {
  EditPostCubit() : super(EditPostInitial());
  static EditPostCubit? get(context) => BlocProvider.of(context);

  Dio dio = Dio();
  List<File?> newImages = List.generate(
    25,
    (index) => null,
  ); // صور جديدة من الجهاز

  List<String> oldImagePaths = [];
  List<String> oldImageUrls = [];

  int? _mainCategoryId;
  int? _subCategoryId;
  bool? isExport;

  List<String> exportTo = [];
  void updateExportTo(List<String> selectedValues) {
    exportTo = selectedValues;
    print("...........updateExportTo..............${exportTo}");

    // emit(EditPostDataInitialized());
  }

  String? sellingPriceAsking;
  final List<String> SellingPricelist = ['Asking', 'Typing...'];

  void updatesellingPriceAsking(String? value) {
    sellingPriceAsking = value;
    //emit(EditPostSellingPriceAskingUpdated());
    // emit(EditPostDataInitialized());
  }

  String? sellingPriceValue;
  double? sellingPrice;

  void updateSellingPrice(String? value) {
    sellingPriceValue = value;
    sellingPrice = double.tryParse(sellingPriceValue ?? "0") ?? 0.0;
    // emit(EditPostSellingPriceediteUpdated());
    //emit(EditPostDataInitialized());
  }

  String? monthlyPriceAsking;
  final List<String> MonthlyPricelist = ['Asking', 'Typing...'];
  void updatemonthlyPriceAsking(String? value) {
    monthlyPriceAsking = value;
    ;
  }

  String? monthlyPriceValue;
  double? monthlyPrice;

  void updateMonthlyPrice(String? value) {
    monthlyPriceValue = value;
    monthlyPrice = double.tryParse(monthlyPriceValue ?? "0") ?? 0.0;
  }

  String? exportPriceAsking;
  final List<String> exportPricelist = ['Asking', 'Typing...'];
  void updateexportPriceAsking(String? value) {
    exportPriceAsking = value;
  }

  String? ExportpriceValue;
  double? Exportprice;
  void updateExportPrice(String? value) {
    ExportpriceValue = value;
    Exportprice = double.tryParse(ExportpriceValue ?? "0") ?? 0.0;
  }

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

  String? modelYearValue;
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
  void updateModelYear(String? value) {
    modelYearValue = value;
    print("modelYearValue....cubit........${modelYearValue}");
  }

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

  String? littersValue;
  void updatelittersValue(String? value) {
    littersValue = value;
  }

  String? cylinderValue;
  final List<String> cylinderList = [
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
    // 'V15',
    // 'V16',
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
  final List<String> kilometresList = ["Km", "Mile"];

  void updatekilometresValue(String? value) {
    kilometresValue = value;
    //emit(EditPostDataInitialized());
  }

  String? zeroTypingValue;
  final List<String> zeroTypingList = ["Zero", "Typing"];

  String? specsTrimValue;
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
  ];

  void updateBodyType(String? newValue) {
    if (newValue == null || newValue.isEmpty) {
      bodyTypeValue = null;
    } else if (bodyTypeList.contains(newValue)) {
      bodyTypeValue = newValue;
    } else {
      // يمكنك اختيار أول عنصر إذا لم توجد القيمة
      bodyTypeValue = bodyTypeList.first;
    }
    //emit(EditPostDataInitialized());

    //emit(BodyTypeUpdated()); // ← إرسال الحالة الجديدة
  }

  String? carMakeOriginValue;
  final List<String> carMakeOriginList = [
    'Germany', // Brands like Audi, BMW, Mercedes-Benz, Volkswagen
    'Japan', // Brands like Toyota, Honda, Nissan, Subaru
    'USA', // Brands like Ford, Chevrolet, Tesla, Dodge
    'Italy', // Brands like Ferrari, Lamborghini, Fiat, Maserati
    'France', // Brands like Peugeot, Citroen, Renault
    'UK', // Brands like Jaguar, Aston Martin, Bentley, Mini
    'South Korea', // Brands like Hyundai, Kia
    'Sweden', // Brands like Volvo
    'India', // Brands like Tata, Mahindra
    'China', // Brands like BYD, Geely, Great Wall
    'Spain', // Brands like SEAT
    'Czech Republic', // Brands like Skoda
    'Australia', // Brands like Holden
  ];

  String? regionalSpecsValue;
  final List<String> regionalSpecsList = [
    'Middle East', // Features for cars sold in the Middle East
    'North America', // Features for cars sold in North America
    'Europe', // Features for cars sold in European countries
    'Asia', // Features for cars sold in Asian markets
    'Africa', // Features for cars sold in African countries
    'Australia', // Features for cars sold in Australia
    'Latin America', // Features for cars sold in Latin American countries
  ];

  String? carConditionValue;
  final List<String> carConditionList = [
    'New',
    'Used',
    'Damaged',
    //'Restored',
    //'Salvage',
  ];
  String? ConversationBodyValue;
  final List<String> ConversationBodyList = [
    'Full Body',
    'Interface',
    'Kit',
    'Front & Back interface',
  ];
  void updateConversationBody(String? value) {
    ConversationBodyValue = value;
    // emit(EditPostmonthlyPriceAskingUpdated());
    //emit(EditPostDataInitialized());
  }

  String? sunRoofValue;
  final List<String> sunRoofList = ['SunRoof', 'Panorama', 'No Have'];

  String? IntColorValue; //'Internal Color', 'External Color',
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

  String? ExtColorValue; //'Internal Color', 'External Color',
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

  String? doorsValue;
  final List<String> doorsList = ['4/5', '2/3'];

  String? seatsValue;
  final List<String> seatsList = ['2', '3', '4', '5', '6', '7'];

  String? steeringSideValue;
  final List<String> steeringSideList = ['Left-hand drive', 'Right-hand drive'];

  void updateMotorWorld(String? value) {
    motorWorldValue = value;
    //emit(EditPostDataInitialized());
  }

  ///selling price info
  String? motorWorldValue = "Heigh performance Motors";
  final motorWorldList = [
    'Heigh performance Motors',
    'Old Motors',
    'Light anf Medium Motors',
    'Commercial Motors',
    'Specail Motors',
    'Modified & Custom Motors',
    // 'Terrian Motors',
    // 'Service Motors',
    // 'Heavy Motors'
  ];

  String? taxVatValue;
  final List<String> taxVatList = [
    'Included (5%)',
    'Excluded (5%)',
    'Included (10%)',
    'Tax-Free',
    'Custom VAT',
    'Exempt from VAT',
  ];

  String? warrantyValue;
  final List<String> warrantyList = [
    "UAE Agent Warranty",
    "Certified Warranty",
    "Seller Warranty Until Registration",
    "Seller Warranty Until Delivery",
  ];

  void updateWarranty(String? value) {
    warrantyValue = value;
    //emit(EditPostDataInitialized());
  }

  String? insuranceValue;
  final List<String> insuranceList = [
    'Comprehensive Insurance',
    'Third-Party Liability Insurance',
    'Fire and Theft Insurance',
    'Third-Party, Fire, and Theft Insurance',
    'No Insurance',
  ];

  String? MaintenanceValue;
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
  final List<String> locationList = ["Dubai", "Sharjah"];

  void updatelocationValue(String? value) {
    locationValue = value;
    //emit(EditPostDataInitialized());
  }

  String? sellingCountryValue;
  final List<String> sellingCountryList = [
    "Selling In UAE only",
    "Selling To Export only",
    "UAE & Export Selling",
  ];

  void updateSellingCountry(String? value) {
    sellingCountryValue = value;
    //emit(EditPostDataInitialized());
  }

  String? PaymentMethodValue;
  final List<String> PaymentMethodList = [
    'Cash Payment',
    'Bank Loan',
    'Personal Cheques',
    'Cash Payment & Bank Loan',
  ];

  void updatePaymentMethod(String? value) {
    PaymentMethodValue = value;
    //emit(EditPostDataInitialized());
  }

  final sellingPriceNumberController = TextEditingController();
  final monthlyPriceNumberController = TextEditingController();
  // Using global controllers from add&update.dart to sync with ContactInformation widget
  // final phoneController = TextEditingController();
  // final whatsAppController = TextEditingController();
  final kmOrMileController = TextEditingController();
  final modelYearController = TextEditingController();
  final fuelValueController = TextEditingController();
  final transmissionValueController = TextEditingController();
  final driveSystemValueController = TextEditingController();
  final littersValueController = TextEditingController();
  final cylinderValueController = TextEditingController();
  final engineAspiratedValueController = TextEditingController();
  final kilometresValueController = TextEditingController();
  final zeroTypingValueController = TextEditingController();
  final carConditionValueController = TextEditingController();
  final carMakeOriginValueController = TextEditingController();
  final regionalSpecsValueController = TextEditingController();
  final bodyTypeValueController = TextEditingController();
  final specsTrimValueController = TextEditingController();
  final IntColorValueController = TextEditingController();
  final ExtColorValueController = TextEditingController();
  final steeringSideValueController = TextEditingController();
  final doorsValueController = TextEditingController();
  final seatsValueController = TextEditingController();
  final sunRoofValueController = TextEditingController();
  final conversationBodyValueController = TextEditingController();
  final motorWorldValueController = TextEditingController();
  final warrantyValueController = TextEditingController();
  final sellingCountryValueController = TextEditingController();
  final paymentMethodValueController = TextEditingController();
  final locationValueController = TextEditingController();
  final cat1Controller = TextEditingController();
  final cat2Controller = TextEditingController();
  final sellingPriceAskingController = TextEditingController();
  final monthlyPriceAskingController = TextEditingController();

  void initializeDataFromPost(Post? postModel) {
    emit(EditPostLoadingState());
    try {
      sellingPriceNumberController.clear();
      monthlyPriceNumberController.clear();
      paymentMethodValueController.clear();
      kmOrMileController.clear();
      locationValueController.clear();

      if (postModel?.post == null) return;

      final postData = postModel!.post!;
      _mainCategoryId = postData.mainCategoryId;
      _subCategoryId = postData.subCategoryId;
      print("Before initializing images");

      // 📷 تهيئة الصور
      try {
        if (postData.images != null && postData.images!.isNotEmpty) {
          print(
            "✅ postData.images غير فارغة وتحتوي على ${postData.images!.length} صورة",
          );

          // حفظ المسارات الأصلية كـ URLs
          oldImageUrls = List<String>.from(postData.images!);

          print("✅ oldImageUrls تم تهيئتها بنجاح: $oldImageUrls");

          // تحديث imageFileX فقط إذا كانت الصور موجودة محليًا (اختيار المستخدم)
          for (int i = 0; i < postData.images!.length; i++) {
            String imagePath = postData.images![i];
            String fullImageUrl = '${ApiConstants.imageApi}$imagePath';

            print("🖼️ [Index: $i] - Image Path: $imagePath");
            print("🌐 [Index: $i] - Full URL: $fullImageUrl");

            // فقط لتحديث imageFileX (إذا تم اختيار صورة جديدة لاحقًا)

            if (postData.images != null && postData.images!.isNotEmpty) {
              oldImageUrls = List<String>.from(postData.images!);
              print("✅ oldImageUrls تم تحميلها وعددها: ${oldImageUrls.length}");
            }
          }
        } else {
          print("❌ postData.images فارغة أو null");
        }
      } catch (e, s) {
        print("⚠️ Error in image initialization: $e\n$s");
      }
      print("After initializing images");

      // Update car make, model, trim
      carMakeValue = postData.carMake;
      carModelValue = postData.carModel;
      carTrimValue = postData.carTrim;

      // Model Year
      modelYearValue = (postData.modelYear ?? "")
          .toString()
          .split('.')
          .first; // ← تحويل "2004.0" إلى "2004"

      // Technical Info
      fuelValue = postData.fuel ?? "Petrol";
      transmissionValue = postData.transmission ?? "AT";
      driveSystemValue = postData.driveSystem ?? "FWD";
      littersValue = postData.litters ?? "0.5L";
      cylinderValue = postData.cylinder ?? "V2";
      engineAspiratedValue = postData.engineAspirated ?? "Electric";

      // Car Condition
      carConditionValue = postData.conditionMotor ?? "Used";

      // Car Specs & Body
      bodyTypeValue = postData.bodyCategory ?? "Micro";
      specsTrimValue = postData.specsTrim ?? "Full";
      carMakeOriginValue = postData.carmakeOrigin ?? "Germany";
      regionalSpecsValue = postData.regionalSpecs ?? "Middle East";
      sunRoofValue = postData.sunRoof ?? "SunRoof";
      IntColorValue = postData.intColor ?? "Black";
      ExtColorValue = postData.extColor ?? "Black";
      steeringSideValue = postData.steeringSide ?? "Left-hand drive";
      doorsValue = postData.doors ?? "4/5";
      seatsValue = postData.seats ?? "5";
      ConversationBodyValue = postData.conversionBody ?? "Full Body";
      locationValue = postData.location ?? "";
      // millageKm is the unit type (Km/Mile), millageMill is the numeric value
      kilometresValue = postData.millageKm; // Unit type: "Km" or "Mile"
      kilometrestypeValue = postData.millageMill != null
          ? postData.millageMill!.toString().replaceAll('.0', '')
          : "0"; // Numeric value
      isExport = postData.isExport;

      if (isExport == true) {
        exportPriceAsking = isExport == true ? "Typing..." : "Asking";
        ExportpriceValue = postData.priceForExport?.toString().replaceAll(
          '.0',
          '',
        );
        exportTo = postData.exportTo ?? [];
      }

      print(".........isExport...........${isExport}");

      // ✨ Selling Information from usedAndNew
      if (postData.usedAndNew != null) {
        print(".........postData.usedAndNew...........${postData.isExport}");
        UsedAndNew usedAndNew = postData.usedAndNew!;

        warrantyValue = usedAndNew.warranty;
        sellingCountryValue = usedAndNew.sellingUAEOnly;
        PaymentMethodValue = usedAndNew.paymentMethod;
        sellingPriceAsking = usedAndNew.sellingPriceasking;
        sellingPriceValue = usedAndNew.sellingPriceNumber
            ?.toString()
            .replaceAll('.0', '');
        monthlyPriceAsking = usedAndNew.monthlyPriceasking
            ?.toString()
            .replaceAll('.0', '');
        monthlyPriceValue = usedAndNew.monthlyPriceNumder
            ?.toString()
            .replaceAll('.0', '');
        print(".........warrantyValue...........${warrantyValue}");
        print(".........sellingCountryValue...........${sellingCountryValue}");
        print(".........PaymentMethodValue...........${PaymentMethodValue}");
        print(".........sellingPriceAsking...........${sellingPriceAsking}");
        print(".........sellingPriceValue...........${sellingPriceValue}");
        print(".........monthlyPriceAsking...........${monthlyPriceAsking}");
        print(".........monthlyPriceValue...........${monthlyPriceValue}");
        print(".........locationValue...........${locationValue}");
        print(".........kilometresValue...........${kilometresValue}");
        print(".........kilometrestypeValue...........${kilometrestypeValue}");

        sellingPriceAskingController.text = sellingPriceAsking ?? "";
        monthlyPriceAskingController.text = monthlyPriceAsking ?? "";
        sellingPriceNumberController.text = sellingPriceValue ?? "";
        monthlyPriceNumberController.text = monthlyPriceValue ?? "";
        paymentMethodValueController.text = PaymentMethodValue ?? "";
        locationValueController.text = locationValue ?? "";
        exportToValue = exportTo;
        ExportpriceValue = postData.priceForExport?.toString().replaceAll(
          '.0',
          '',
        );
        exportPriceAsking = postData.isExport != true ? "Typing..." : "Asking";
      }
      print(".........exportPriceAsking...........${exportPriceAsking}");
      print(".........ExportpriceValue...........${ExportpriceValue}");
      // Using global controllers from add&update.dart
      phoneController?.text = postData.mobile ?? "";
      whatsAppController?.text = postData.whatsapp ?? "";

      // kmOrMileController should contain the numeric value (millageMill), not the unit type
      // kilometrestypeValue already contains the numeric value from postData.millageMill
      print(
        ".......editPostCubit..kilometrestypeValue...........${kilometrestypeValue}",
      );
      kmOrMileController.text = kilometrestypeValue ?? "0";
      motorWorldValue = postData.motorWord ?? "Heigh performance Motors";

      emit(EditPostLoaded());
    } catch (e) {
      emit(EditPostErrorState(errorMessage: "Failed to load edit data"));
    }
  }

  final String cat1 = 'sell';
  final List<String> cat1_list = ['sell', 'auction', 'swap'];

  final String cat2 = 'new';
  final List<String> cat2_list = ['new', 'damaged', 'used'];

  /// Builds a [Post] from current edit form state for preview.
  Post collectPostData() {
    final isDamage = carConditionValue == "Damaged";
    final isRent = profileBusinessCity == "Rental";
    final isExportFlag =
        (isExport ?? false) &&
        exportTo.isNotEmpty &&
        (ExportpriceValue != null && ExportpriceValue!.isNotEmpty);

    // Combine images: new file paths first, then old URLs (for preview display)
    final maxLen = newImages.length > oldImageUrls.length
        ? newImages.length
        : oldImageUrls.length;
    final List<String> imageList = [];
    for (int i = 0; i < maxLen; i++) {
      if (i < newImages.length && newImages[i] != null) {
        final path = newImages[i]!.path;
        if (path.isNotEmpty) imageList.add(path);
      } else if (i < oldImageUrls.length && oldImageUrls[i].isNotEmpty) {
        imageList.add(oldImageUrls[i]);
      }
    }

    final sellingPriceNum = double.tryParse(sellingPriceValue ?? "0") ?? 0.0;
    final monthlyPriceNum = double.tryParse(monthlyPriceValue ?? "0") ?? 0.0;

    return Post(
      user: User(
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
        mainCategoryId: _mainCategoryId,
        subCategoryId: _subCategoryId,
        images: imageList,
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
        millageMill: carConditionValue == "New"
            ? 0.0
            : (kmOrMileController.text.trim().isEmpty)
            ? 0.0
            : (kmOrMileController.text.trim().toLowerCase() == "zero"
                  ? 0.0
                  : double.tryParse(kmOrMileController.text) ?? 0.0),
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
                    ? sellingPriceNum.toString()
                    : "0",
                asking: sellingPriceAsking,
                typingNumder: sellingPriceAsking == "Typing..."
                    ? sellingPriceNum
                    : 0.0,
              )
            : null,
        usedAndNew: !isDamage
            ? UsedAndNew(
                warranty: warrantyValue,
                sellingUAEOnly: sellingCountryValue,
                paymentMethod: PaymentMethodValue ?? paymentMethodValue,
                sellingPriceasking: sellingPriceAsking,
                sellingPriceNumber: sellingPriceAsking == "Typing..."
                    ? sellingPriceNum
                    : 0.0,
                monthlyPriceasking: monthlyPriceAsking,
                monthlyPriceNumder: monthlyPriceAsking == "Typing..."
                    ? monthlyPriceNum
                    : 0.0,
              )
            : null,
        auctionUsed:
            (profileBusinessGate == "Auction" && carConditionValue == "Used")
            ? AuctionUsed(sale: saleValue, keys: keysValue, start: startValue)
            : null,
        isRent: isRent,
        rentType: isRent ? [] : null,
        isExport: isExportFlag,
        exportTo: isExportFlag ? exportTo : null,
        priceForExport: isExportFlag
            ? (double.tryParse(ExportpriceValue ?? "0") ?? 0.0)
            : null,
      ),
    );
  }

  Future<void> editPost(int id) async {
    emit(EditPostLoadingState());
    print(".........exportTo...........${exportTo}");
    print(".........exportPriceAsking...........${exportPriceAsking}");
    print(".........ExportpriceValue...........${ExportpriceValue}");

    // Debug: Check newImages before processing
    debugPrint("🔍 editPost called - Checking newImages:");
    int imagesCount = newImages.where((f) => f != null).length;
    debugPrint("🔍 Total images in newImages: $imagesCount");
    for (int i = 0; i < newImages.length; i++) {
      if (newImages[i] != null) {
        debugPrint("  📷 Index $i: ${newImages[i]!.path}");
      }
    }

    double currentBid = double.tryParse(sellingPriceValue ?? "0") ?? 0.0;

    final isDamage = carConditionValue == "Damaged";
    final primaryDamage = isDamage ? primaryValues : null;
    final secondaryDamage = isDamage ? secondaryValue : null;

    String millageMill;
    if (carConditionValue == "New") {
      millageMill = "0";
    } else if (kmOrMileController.text.isEmpty) {
      emit(
        EditPostErrorState(
          errorMessage: "Please enter a valid number for mileage.",
        ),
      );
      return;
    } else {
      // Clean the text: remove any non-numeric characters except decimal point
      String cleanedText = kmOrMileController.text.trim();

      // Handle "Zero" or "zero" case
      if (cleanedText.toLowerCase() == "zero") {
        millageMill = "0";
      } else {
        // Remove any unit labels (Km, Mile, etc.) and keep only numbers
        cleanedText = cleanedText.replaceAll(RegExp(r'[^0-9.]'), '');

        // Validate that it's a valid number
        if (cleanedText.isEmpty || double.tryParse(cleanedText) == null) {
          emit(
            EditPostErrorState(
              errorMessage: "Please enter a valid number for mileage.",
            ),
          );
          return;
        }

        millageMill = cleanedText;
      }
    }

    // ------------------ IMAGES ------------------
    // Combine new images and old images (that weren't replaced)
    // Maintain order: use new image if exists, otherwise use old image
    List<MultipartFile> imageFiles = [];
    debugPrint("📤 Preparing images for upload...");
    debugPrint("📤 Total newImages list length: ${newImages.length}");
    debugPrint("📤 Total oldImageUrls list length: ${oldImageUrls.length}");

    // Determine max index to process
    final maxIndex = newImages.length > oldImageUrls.length
        ? newImages.length
        : oldImageUrls.length;

    int newImagesCount = 0;
    int oldImagesCount = 0;

    // Process each index: new image has priority over old image
    for (int i = 0; i < maxIndex; i++) {
      // Check if there's a new image at this index
      if (i < newImages.length && newImages[i] != null) {
        final file = newImages[i]!;
        debugPrint("📤 Found NEW image at index $i: ${file.path}");
        if (file.existsSync()) {
          debugPrint("✅ New file exists, adding to upload list");
          imageFiles.add(await MultipartFile.fromFile(file.path));
          newImagesCount++;
        } else {
          debugPrint("❌ New file does not exist: ${file.path}");
        }
      }
      // If no new image, check for old image
      else if (i < oldImageUrls.length && oldImageUrls[i].isNotEmpty) {
        try {
          final oldImageUrl = oldImageUrls[i];
          debugPrint("📥 Downloading OLD image at index $i: $oldImageUrl");
          final file = await _downloadImageFromUrl(oldImageUrl);
          if (file != null && file.existsSync()) {
            debugPrint("✅ Old image downloaded, adding to upload list");
            // Extract file extension and create a short filename to avoid Windows path length limit
            final fileExtension = file.path.contains('.')
                ? file.path.substring(file.path.lastIndexOf('.'))
                : '.jpg';
            final uuid = const Uuid();
            final shortFileName =
                'img_${uuid.v4().substring(0, 8)}$fileExtension';
            imageFiles.add(
              await MultipartFile.fromFile(file.path, filename: shortFileName),
            );
            oldImagesCount++;
          } else {
            debugPrint("❌ Failed to download old image: $oldImageUrl");
          }
        } catch (e) {
          debugPrint("❌ Error downloading old image at index $i: $e");
        }
      }
    }

    debugPrint(
      "📤 Total images to upload: ${imageFiles.length} ($newImagesCount new + $oldImagesCount old)",
    );

    // Safe defaults for boolean values
    final bool safeIsExport = isExport ?? false;
    final bool safeIsRent = false;

    // ------------------ FORM DATA ------------------
    final formData = FormData.fromMap({
      'Images': imageFiles,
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
      'MillageKm': kilometresValue,
      'MillageMill': millageMill,
      'CarmakeOrigin': carMakeOriginValue,
      'RegionalSpecs': regionalSpecsValue,
      'BodyCategory': bodyTypeValue ?? bodyType,
      'SpecsTrim': specsTrimValue,
      'ExtColor': ExtColorValue,
      'IntColor': IntColorValue,
      'SteeringSide': steeringSideValue,
      'Doors': doorsValue,
      'Seats': seatsValue,
      'SunRoof': sunRoofValue,
      'ConversionBody': ConversationBodyValue,

      // IMPORTANT: Correct spelling for backend
      'MotorWord': postMotorWorld ?? motorWorldValue,

      'Warranty': warrantyValue,
      'SellingUAEOnly': sellingCountryValue,
      'PaymentMethod': PaymentMethodValue ?? paymentMethodValue,
      'SellingPriceNumber': sellingPrice,
      'SellingPriceasking': sellingPriceAsking,
      'MonthlyPriceNumder': monthlyPrice,
      'MonthlyPriceasking': monthlyPriceAsking,
      'Mobile': phoneController?.text ?? "",
      'Whatsapp': whatsAppController?.text ?? "",
      'Location': locationValue,
      'BusinessGate': profileBusinessGate,
      'ConditionMotor': carConditionValue,
      'IsDamage': isDamage,
      'PrimaryDamage': primaryDamage,
      'SecondaryDamage': secondaryDamage,

      'LossType': null,
      'Sale': null,
      'Keys': null,
      'Start': null,

      'CurrentBid': currentBid.toString(),
      'Asking': null,

      'TypingNumder': sellingPriceAsking == "Typing..."
          ? (double.tryParse(typingNumberController.text) ?? 0)
          : null,

      'IsExport': safeIsExport,
      'ExportTo': exportTo,
      'PriceForExport': exportPriceAsking == "Typing..." ? Exportprice : 0.0,

      'IsRent': safeIsRent,
      'RentType': null,
      'RentTime': null,
    });

    // ------------------ DEBUG PRINTS ------------------
    debugPrint("📤 EditPost FormData Fields:");
    formData.fields.forEach((field) {
      debugPrint('  ${field.key}: ${field.value}');
    });
    debugPrint("📤 EditPost Images Count: ${imageFiles.length}");
    debugPrint("📤 EditPost newImages list status:");
    for (int i = 0; i < newImages.length; i++) {
      if (newImages[i] != null) {
        debugPrint(
          "  📷 Index $i: ${newImages[i]!.path} (exists: ${newImages[i]!.existsSync()})",
        );
      }
    }
    debugPrint("📤 EditPost ID: $id");
    debugPrint("📤 EditPost UserId: $uId");
    debugPrint(
      "📤 EditPost URL: ${ApiConstants.apiBaseUrl}${ApiConstants.editPost}",
    );

    // ------------------ DIO REQUEST (PUT) ------------------
    try {
      // Headers to help ModSecurity trust the request
      final headers = <String, dynamic>{
        ApiConstants.tokenTitle: ApiConstants.tokenBody,
        'Accept': 'application/json',
        'User-Agent': 'DamarotaApp/1.0.0 (Flutter)',
        'Origin': ApiConstants.isLocal
            ? 'http://192.168.70.166:5081'
            : 'https://damarota012-001-site1.rtempurl.com',
        'Referer': '${ApiConstants.imageApi}',
      };

      final response = await dio.put(
        '${ApiConstants.apiBaseUrl}${ApiConstants.editPost}',
        queryParameters: {'id': id, 'userId': uId},
        data: formData,
        options: Options(
          headers: headers,
          // Allow following redirects if needed
          followRedirects: true,
          validateStatus: (status) {
            // Don't throw exception for 403, we'll handle it manually
            return status! < 500;
          },
        ),
      );

      debugPrint(
        '✅ EditPost Response: ${response.statusCode} - ${response.data}',
      );

      if (response.statusCode == 200) {
        logger.i("Edit Post Success");
        emit(EditPostSuccessState());
      } else if (response.statusCode == 403) {
        // Handle 403 ModSecurity block specifically
        final errorMsg =
            response.data?.toString() ??
            'Request blocked by ModSecurity. Please contact support.';
        logger.w("Edit Post Blocked by ModSecurity: ${response.statusCode}");
        logger.w("ModSecurity Response: $errorMsg");
        emit(
          EditPostErrorState(
            errorMessage:
                'ModSecurity blocked the request. Status: ${response.statusCode}\n'
                'Response: $errorMsg\n'
                'Please contact the backend team to whitelist this endpoint or adjust ModSecurity rules.',
          ),
        );
      } else {
        logger.w("Edit Post Failed: ${response.statusCode}");
        emit(EditPostErrorState(errorMessage: 'Error: ${response.statusCode}'));
      }
    } on DioException catch (e, s) {
      debugPrint('❌ DioException: $e');
      debugPrint('❌ Stack: $s');

      final res = e.response;
      debugPrint('⛔ Dio Error Status: ${res?.statusCode}');
      debugPrint('⛔ Dio Error Data: ${res?.data}');
      debugPrint('⛔ Dio Error Headers: ${res?.headers}');
      debugPrint('⛔ Dio Error Message: ${res?.statusMessage}');
      debugPrint('⛔ Dio Request Path: ${res?.requestOptions.path}');
      debugPrint('⛔ Dio Request Method: ${res?.requestOptions.method}');

      logger.e("Dio Error: ${e.toString()}");

      // Extract error message from response if available
      String errorMessage = 'Unknown error occurred';
      if (res != null) {
        if (res.data != null) {
          if (res.data is Map) {
            errorMessage =
                res.data['message']?.toString() ??
                res.data['error']?.toString() ??
                res.data.toString();
          } else {
            errorMessage = res.data.toString();
          }
        } else {
          errorMessage = res.statusMessage ?? 'HTTP ${res.statusCode}';
        }
      } else {
        errorMessage = e.message ?? e.toString();
      }

      emit(EditPostErrorState(errorMessage: errorMessage));
    } catch (e, s) {
      debugPrint('❌ Unknown Error: $e');
      debugPrint('❌ Stack: $s');
      logger.e("Unknown Error: ${e.toString()}");
      emit(EditPostErrorState(errorMessage: e.toString()));
    }
  }

  void resetLocalVariables() {
    newImages = List.generate(25, (_) => null);

    oldImageUrls.clear();

    // Reset Controllers
    kmOrMileController.clear();
    modelYearController.clear();
    fuelValueController.clear();
    transmissionValueController.clear();
    driveSystemValueController.clear();
    littersValueController.clear();
    cylinderValueController.clear();
    engineAspiratedValueController.clear();
    kilometresValueController.clear();
    zeroTypingValueController.clear();

    carConditionValueController.clear();

    carMakeOriginValueController.clear();
    regionalSpecsValueController.clear();
    bodyTypeValueController.clear();
    specsTrimValueController.clear();

    IntColorValueController.clear();
    ExtColorValueController.clear();
    steeringSideValueController.clear();
    doorsValueController.clear();
    seatsValueController.clear();
    sunRoofValueController.clear();

    conversationBodyValueController.clear();
    motorWorldValueController.clear();
    warrantyValueController.clear();

    sellingCountryValueController.clear();
    paymentMethodValueController.clear();
    locationValueController.clear();

    cat1Controller.clear();
    cat2Controller.clear();
    sellingPriceAskingController.clear();

    // Reset Non-Controller Variables
    motorWorldValue = null;
    bodyTypeValue = null;
    warrantyValue = null;
    sellingCountryValue = null;
    locationValue = null;

    print(
      "All local variables and controllers in EditPostCubit have been reset.",
    );
  }

  File? getImageFile(int index) {
    if (index >= 0 && index < newImages.length) {
      return newImages[index];
    }
    return null;
  }

  Future<void> pickImage(
    int index,
    ImagePicker picker, {
    ImageSource source = ImageSource.gallery,
  }) async {
    debugPrint(
      "📸 Starting to pick image at index $index from ${source == ImageSource.gallery ? 'Gallery' : 'Camera'}",
    );
    final image = await picker.pickImage(source: source);

    if (image != null && index >= 0 && index < newImages.length) {
      final file = File(image.path);

      // Verify file exists
      if (!file.existsSync()) {
        debugPrint("❌ File does not exist after picking: ${file.path}");
        return;
      }

      // Remove old image URL at this index if exists (replaced by new image)
      if (index < oldImageUrls.length) {
        oldImageUrls.removeAt(index);
      }

      newImages[index] = file;
      debugPrint("✅ Image picked at index $index: ${image.path}");
      debugPrint("✅ File exists: ${file.existsSync()}");
      debugPrint("✅ newImages[$index] saved: ${newImages[index]?.path}");
      debugPrint(
        "✅ Total newImages with files: ${newImages.where((f) => f != null).length}",
      );

      emit(
        EditPostDataUpdated(
          newImages: [...newImages], // نسخة جديدة من القائمة
          oldImageUrls: [...oldImageUrls], // إذا كانت تحتاج لتحديث
        ),
      );
    } else {
      if (image == null) {
        debugPrint("❌ No image selected by user");
      } else {
        debugPrint("❌ Invalid index: $index (max: ${newImages.length - 1})");
      }
    }
  }

  void removeImage(int index) {
    if (index >= 0 && index < newImages.length) {
      // Remove new image if exists
      newImages[index] = null;

      // Also remove old image URL if exists at this index
      if (index < oldImageUrls.length) {
        oldImageUrls.removeAt(index);
      }

      emit(
        EditPostDataUpdated(
          newImages: [...newImages],
          oldImageUrls: [...oldImageUrls],
        ),
      );
    }
  }

  Future<File?> _downloadImageFromUrl(String imageUrl) async {
    try {
      // Construct full URL if needed
      String fullUrl = imageUrl;
      if (!imageUrl.startsWith('http://') && !imageUrl.startsWith('https://')) {
        fullUrl = '${ApiConstants.imageApi}$imageUrl';
      }

      debugPrint("📥 Downloading image from: $fullUrl");

      // Download image using Dio
      final response = await dio.get(
        fullUrl,
        options: Options(
          responseType: ResponseType.bytes,
          headers: {ApiConstants.tokenTitle: ApiConstants.tokenBody},
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        // Get temporary directory
        final tempDir = Directory.systemTemp;
        final fileName = imageUrl
            .split('/')
            .last
            .replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final file = File('${tempDir.path}/edit_post_${timestamp}_$fileName');

        // Write bytes to file
        await file.writeAsBytes(response.data as Uint8List);
        debugPrint("✅ Image downloaded and saved to: ${file.path}");

        return file;
      } else {
        debugPrint("❌ Failed to download image: Status ${response.statusCode}");
        return null;
      }
    } catch (e, stackTrace) {
      debugPrint("❌ Error downloading image from $imageUrl: $e");
      debugPrint("❌ Stack trace: $stackTrace");
      return null;
    }
  }
}
