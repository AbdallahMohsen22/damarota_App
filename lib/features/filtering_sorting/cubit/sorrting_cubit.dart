import 'dart:async';
import 'dart:developer';

import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/trade_screens/trade_zone_screens/motor_zone/cubit/motor_zone_cubit.dart';
import 'package:damarota_new/features/post/model/post_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc/bloc.dart';
import '../../../core/shared_constants.dart';
import '../sort_filter_variable.dart';

part 'sorrting_state.dart';

class SortingCubits extends Cubit<SortingStates> {
  SortingCubits() : super(SortingInitial());
  static SortingCubits get(context) => BlocProvider.of(context);
  // ******************************** Lists for sorting & filtering ******************************** \\
  // final List<String> modelYearList = [
  //   'All',
  //   ...List.generate(2026 - 1925 + 1, (index) => (1925 + index).toString()),
  // ];

  final List<String> modelYearList = [
    'All',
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

  /// Cylinder
  List<String> cylinderValues = [];
  List<String> cylinderList = [
    'All',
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

  final List<String> rentTypelist = [
    'All',
    'Daily',
    'Monthly',
    'Yearly',
    'Weekly',
  ];

  ///driveSystemList
  List<String> driveSystemList = ['All', "FWD", 'RWD', 'AWD', '2WD', '4WD'];

  /// fuel
  List<String> filterLitersList = [
    'All',
    for (double i = 0.5; i <= 14.0; i += 0.1) '${i.toStringAsFixed(1)} L',
  ];
  // List<String> littersList = [
  //   'All',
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
  //   // '0.5L',
  //   // '0.6L',
  //   // '0.7L',
  //   // '0.8L',
  //   // '0.9L',
  //   // '1.0L',
  //   // '2.0L',
  //   // '3.0L',
  //   // '4.0L',
  //   // '5.0L',
  //   // '6.0L',
  //   // '7.0L',
  //   // '8.0L',
  //   // '9.0L',
  // ];

  /// EngineAspiratedList
  List<String> engineAspiratedList = [
    'All',
    'Electric',
    'Hybrid',
    'Turbo',
    'Twin-Turbo',
    'Turbocharged',
    'Supercharged',
    'Naturally',
  ];

  /// CarConditionList
  List<String> carConditionList = ['All', 'New', 'Used', 'Damaged'];

  /// Regional Specs
  List<String> regionalSpecsList = [
    'All',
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

  /// car Make  Origin
  List<String> carMakeOriginList = [
    'All',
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

  /// Transmission
  List<String> transmissionValue = [];
  List<String> transmissionList = ["All", "AT", "MT"];

  ///  int Color
  List<String> IntColorList = [
    'All',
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
  ];

  ///  ext Color
  List<String> ExtColorList = [
    'All',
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
  ];

  ///  Steering Side
  List<String> steeringSideList = [
    'All',
    'Left-hand drive',
    'Right-hand drive',
  ];

  /// doors
  List<String> doorsList = ['All', '2', '3', '4', '5+'];

  /// seats
  List<String> seatsList = ['All', '2', '4', '5', '6', '7', '8', '8+'];

  ///
  /// Conversion Body
  List<String> ConversationBodyList = [
    'All',
    'Full Body',
    'Interface',
    'Kit',
    'Front & Back interface',
    'Origin',
  ];

  ///  Roof
  List<String> sunRoofList = ['All', 'SunRoof', 'Panorama', 'No Have'];

  ///  Specs Trim
  List<String> specsTrimList = [
    'All',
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

  /// Fuel
  List<String> fuelValue = [];
  List<String> fuelList = ['All', "Petrol", "Diesel", "Hybrid", "Electric"];

  /// Body Type
  List<String> bodyTypeValue = [];
  List<String> bodyTypeList = [
    'All',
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
    "ATV",
    "3 Wheels",
    "UTV",
    "Jet Water",
    "Sigh Seeing",
    "Golf Cart",
    "Truck",
    "Trailer",
    "Equipment",
  ];

  /// KM OR Mile
  List<String> kilometresList = ['All', "Kms", "Mile"];

  List<String> primaryList = [
    'All',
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
    'All',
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
    'All',
    'Nill',
    'Drowned',
    'Burned',
    'Stored',
    'Accident',
    'Violations',
  ];
  List<String> y_n = ['All', 'Yes', 'No'];
  final List<String> warrantyList = [
    'All',
    "UAE Agent Warranty",
    "Certified Warranty",
    "Seller Warranty Until Registration",
    "Seller Warranty Until Delivery",
  ];
  final List<String> sellingCountryList = [
    'All',
    "Selling In UAE only",
    "Selling To Export only",
    "UAE & Export Selling",
  ];

  final List<String> PaymentMethodList = [
    'All',
    'Cash Payment',
    'Bank Loan',
    'Personal Cheques',
    //'Cash-Bank-Personal Cheques',
    'Cash Payment & Bank Loan & Personal Cheques',
  ];

  final List<String> SellingPricelist = ['All', 'Asking', 'Typing...'];

  final List<String> MonthlyPricelist = ['All', 'Asking', 'Typing...'];

  List<Post> sellNew = [];
  List<Post> sellUsed = [];
  List<Post> sellDamage = [];

  /// Drive System
  // ******************************** Variable Sorting Cubit ******************************** \\
  // Post? post;
  Dio dio = Dio();
  List<Post>? postList;

  // ******************************** All Posts Sort Value  ******************************** \\

  // Future sortFilterAllField() async {
  //   emit(PostsLoading());
  //   final businessGate = sortBusinessGate?.toLowerCase() ?? 'Sell';
  //   final conditionMotor = sortConditionMotor?.toLowerCase() ?? 'New';

  //   await dio.get(
  //     '${ApiConstants.apiBaseUrl}${ApiConstants.filterSortOnPosts}',
  //     queryParameters: {
  //       "CarMake": sortCarMake,
  //       'CarModel': sortCarModel,
  //       "CarTrim": sortCarTrim,
  //       "Fuel": sortFuel,
  //       "Transmission": sortTransmission,
  //       "DriveSystem": sortDriveSystem,
  //       "Litters": sortLitters,
  //       "Cylinder": sortCylinder ?? ['V5'],
  //       "EngineAspirated": sortEngineAspirated,
  //       "MillageKm": sortMillageKm,
  //       "CarmakeOrigin": sortCarMakeOrigin,
  //       "RegionalSpecs": sortRegionalSpecs,
  //       "BodyCategory": sortBodyCategory,
  //       "SpecsTrim": sortSpecsTrim,
  //       "ExtColor": sortExtColor,
  //       "IntColor": sortIntColor,
  //       "SteeringSide": sortSteeringSide,
  //       "Doors": sortDoors,
  //       "Seats": sortSeats,
  //       "SunRoof": sortSunRoof,
  //       "ConversionBody": sortConversionBody,
  //       "MotorWord": sortMotorWord,
  //       "Warranty": sortWarranty,
  //       "SellingUAEOnly": sortSellingUAEOnly,
  //       "userId": uId,
  //       "businessGate": businessGate,
  //       "conditionMotor": conditionMotor,
  //       "Price": sortPrice ?? true,
  //       "KiloMeter": sortKilo ?? true,
  //       "Year": sortYear ?? true,
  //       "Date": sortDate ?? true,
  //     },
  //   ).then((value) {
  //     logger.i(value.statusCode);
  //     if (value.statusCode == 200) {
  //       log("API Call =========>");
  //       log(businessGate);
  //       log(conditionMotor);
  //       logger.i(value.statusCode);

  //       var data = value.data['result'];
  //       List<Map<String, dynamic>> mapList =
  //           List<Map<String, dynamic>>.from(data);
  //       postList = mapList.map((json) => Post.fromJson(json)).toList();
  //       logger.i("sortPrice $sortPrice");
  //       logger.i("sortKilo $sortKilo");
  //       logger.i("sortYear $sortYear");
  //       logger.i("sortDate $sortDate");
  //       emit(PostsSuccess(postList: postList!));
  //     } else {
  //       emit(PostsFailed());
  //       logger.w('API Error');
  //     }
  //   }).catchError((e) {
  //     if (e is DioException) {
  //       if (e.response!.statusCode == 400) {
  //         // Handle the 400 error explicitly
  //         logger.w(e.response!.data.toString());
  //         logger.w('API Response[400]==>>${e.response!.data['messages']}');
  //         emit(PostsFailed());
  //       } else {
  //         // Handle other errors
  //         logger.w('Error====>>>>>> ${e.message}');
  //         emit(PostsFailed());
  //       }
  //     } else {
  //       // Handle other exceptions
  //       logger.w('Error:=========>>>>>>> ${e.toString()}');
  //       emit(PostsFailed());
  //     }
  //   });
  // }
  // Future sortFilterAllField() async {
  //   emit(PostsLoading());
  //   final businessGate = sortBusinessGate?.toLowerCase() ?? 'sell';
  //   final conditionMotor = sortConditionMotor?.toLowerCase() ?? 'new';

  //   // Create query parameters with proper array formatting
  //   final params = Map<String, dynamic>.from({
  //     "userId": uId,
  //     "businessGate": businessGate,
  //     "conditionMotor": conditionMotor,
  //     "Price": sortPrice ?? true,
  //     "KiloMeter": sortKilo ?? true,
  //     "Year": sortYear ?? true,
  //     "Date": sortDate ?? true,
  //   });

  //   // Add array parameters with proper format
  //   void addArrayParams(
  //       Map<String, dynamic> params, String key, List<String>? values) {
  //     if (values != null && values.isNotEmpty) {
  //       // Convert array to proper query string format
  //       params[key] = values;
  //     }
  //   }

  //   // Add all filter parameters
  //   addArrayParams(params, "CarMake", sortCarMake);
  //   addArrayParams(params, "CarModel", sortCarModel);
  //   addArrayParams(params, "CarTrim", sortCarTrim);
  //   addArrayParams(params, "Fuel", sortFuel);
  //   addArrayParams(params, "Transmission", sortTransmission);
  //   addArrayParams(params, "DriveSystem", sortDriveSystem);
  //   addArrayParams(params, "Litters", sortLitters);
  //   addArrayParams(params, "Cylinder", sortCylinder);
  //   addArrayParams(params, "EngineAspirated", sortEngineAspirated);
  //   addArrayParams(params, "MillageKm", sortMillageKm);
  //   addArrayParams(params, "CarmakeOrigin", sortCarMakeOrigin);
  //   addArrayParams(params, "RegionalSpecs", sortRegionalSpecs);
  //   addArrayParams(params, "BodyCategory", sortBodyCategory);
  //   addArrayParams(params, "SpecsTrim", sortSpecsTrim);
  //   addArrayParams(params, "ExtColor", sortExtColor);
  //   addArrayParams(params, "IntColor", sortIntColor);
  //   addArrayParams(params, "SteeringSide", sortSteeringSide);
  //   addArrayParams(params, "Doors", sortDoors);
  //   addArrayParams(params, "Seats", sortSeats);
  //   addArrayParams(params, "SunRoof", sortSunRoof);
  //   addArrayParams(params, "ConversionBody", sortConversionBody);
  //   addArrayParams(params, "MotorWord", sortMotorWord);
  //   addArrayParams(params, "Warranty", sortWarranty);
  //   addArrayParams(params, "SellingUAEOnly", sortSellingUAEOnly);

  //   // Log the complete request for debugging
  //   logger.i(
  //       'Request URL: ${ApiConstants.apiBaseUrl}${ApiConstants.filterSortOnPosts}');
  //   logger.i('Request Params: $params');

  //   try {
  //     final response = await dio.get(
  //       '${ApiConstants.apiBaseUrl}${ApiConstants.filterSortOnPosts}',
  //       queryParameters: params,
  //       options: Options(
  //         validateStatus: (status) =>
  //             status == 200 || status == 404, // Accept 404 as valid response
  //       ),
  //     );

  //     if (response.statusCode == 200) {
  //       var data = response.data['result'];
  //       List<Map<String, dynamic>> mapList =
  //           List<Map<String, dynamic>>.from(data);
  //       postList = mapList.map((json) => Post.fromJson(json)).toList();
  //       emit(PostsSuccess(postList: postList!));
  //     } else if (response.statusCode == 404) {
  //       // Handle "no posts found" case gracefully
  //       postList = [];
  //       emit(PostsSuccess(postList: postList!));
  //       logger.w('No posts found for the selected filters');
  //     } else {
  //       emit(PostsFailed());
  //       logger.w('API Error: ${response.statusCode}');
  //     }
  //   } on DioException catch (e) {
  //     logger.w('Dio Error: ${e.message}');
  //     if (e.response != null) {
  //       logger.w('Response data: ${e.response?.data}');
  //     }
  //     emit(PostsFailed());
  //   } catch (e) {
  //     logger.w('Unexpected Error: ${e.toString()}');
  //     emit(PostsFailed());
  //   }
  // }

  // Future<void> sortFilterAllField() async {
  //   emit(PostsLoading());
  //   final businessGate = sortBusinessGate?.toLowerCase() ?? 'Sell';
  //   final conditionMotor = sortConditionMotor?.toLowerCase() ?? 'New';

  //   final params = <String, dynamic>{
  //     "userId": uId,
  //     "businessGate": businessGate,
  //     "conditionMotor": conditionMotor,
  //   };

  //   void addIfValid(String key, dynamic value) {
  //     if (value != null && value.toString().trim().isNotEmpty) {
  //       params[key] = value;
  //     }
  //   }

  //   addIfValid("Price", sortPrice);
  //   addIfValid("KiloMeter", sortKilo);
  //   addIfValid("Year", sortYear);
  //   addIfValid("Date", sortDate);
  //   addIfValid("IsExport", sortIsExport);
  //   addIfValid("IsRent", sortIsRent);

  //   // Helper function to add array parameters
  //   void addArrayParam(String key, List<String>? values) {
  //     if (values != null && values.isNotEmpty) {
  //       params[key] = values;
  //     }
  //   }

  //   // Add all filter parameters
  //   addArrayParam("CarMake", sortCarMake);
  //   addArrayParam("CarModel", sortCarModel);
  //   addArrayParam("CarTrim", sortCarTrim);
  //   addArrayParam("Fuel", sortFuel);
  //   addArrayParam("Transmission", sortTransmission);
  //   addArrayParam("DriveSystem", sortDriveSystem);
  //   addArrayParam("Litters", sortLitters);
  //   addArrayParam("Cylinder", sortCylinder);
  //   addArrayParam("EngineAspirated", sortEngineAspirated);
  //   addArrayParam("MillageKm", sortMillageKm);
  //   addArrayParam("CarmakeOrigin", sortCarMakeOrigin);
  //   addArrayParam("RegionalSpecs", sortRegionalSpecs);
  //   addArrayParam("BodyCategory", sortBodyCategory);
  //   addArrayParam("SpecsTrim", sortSpecsTrim);
  //   addArrayParam("ExtColor", sortExtColor);
  //   addArrayParam("IntColor", sortIntColor);
  //   addArrayParam("SteeringSide", sortSteeringSide);
  //   addArrayParam("Doors", sortDoors);
  //   addArrayParam("Seats", sortSeats);
  //   addArrayParam("SunRoof", sortSunRoof);
  //   addArrayParam("ConversionBody", sortConversionBody);
  //   addArrayParam("MotorWord", sortMotorWord);
  //   addArrayParam("Warranty", sortWarranty);
  //   addArrayParam("SellingUAEOnly", sortSellingUAEOnly);
  //   addArrayParam("PrimaryDamage", sortPrimaryDamage);
  //   addArrayParam("SecondaryDamage", sortSecondaryDamage);
  //   addArrayParam("LossType", sortLossType);
  //   addArrayParam("Sale", sortSale);
  //   addArrayParam("Keys", sortKeys);
  //   addArrayParam("Start", sortStart);
  //   addArrayParam("CurrentBid", sortCurrentBid);
  //   addArrayParam("ExportTo", sortExportTo);
  //   addArrayParam("RentType", sortRentType);
  //   addArrayParam("SubScriberType", sortSubscriberType);
  //   addArrayParam("SubScriberCity", sortSubscriberCity);

  //   // Add numeric parameter if available
  //   if (sortTypingNumber != null) {
  //     params["TypingNumder"] = sortTypingNumber;
  //   }

  //   // Log the complete request for debugging
  //   logger.i(
  //       'Request URL: ${ApiConstants.apiBaseUrl}${ApiConstants.filterSortOnPosts}');
  //   logger.i('Request Params: $params');

  //   try {
  //     final response = await dio.get(
  //       '${ApiConstants.apiBaseUrl}${ApiConstants.filterSortOnPosts}',
  //       queryParameters: params,
  //       options: Options(
  //         validateStatus: (status) => status == 200 || status == 404,
  //       ),
  //     );

  //     if (response.statusCode == 200) {
  //       var data = response.data['result'];
  //       List<Map<String, dynamic>> mapList =
  //           List<Map<String, dynamic>>.from(data);
  //       postList = mapList.map((json) => Post.fromJson(json)).toList();
  //       emit(PostsSuccess(postList: postList!));
  //     } else if (response.statusCode == 404) {
  //       postList = [];
  //       emit(PostsSuccess(postList: postList!));
  //       logger.w('No posts found for the selected filters');
  //     } else {
  //       emit(PostsFailed());
  //       logger.w('API Error: ${response.statusCode}');
  //     }
  //   } on DioException catch (e) {
  //     logger.w('Dio Error: ${e.message}');
  //     if (e.response != null) {
  //       logger.w('Response data: ${e.response?.data}');
  //     }
  //     emit(PostsFailed());
  //   } catch (e) {
  //     logger.w('Unexpected Error: ${e.toString()}');
  //     emit(PostsFailed());
  //   }
  // }
  Future<void> sortFilterAllField() async {
    final effectiveUserId = (uId != null && uId!.isNotEmpty)
        ? uId!
        : guestUserId;

    final baseParams = <String, dynamic>{
      "userId": effectiveUserId,
      "businessGate": sortBusinessGate?.toLowerCase() ?? 'sell',
      "conditionMotor": sortConditionMotor?.toLowerCase() ?? 'new',
      "SortMainCat": sortMiancat,
      "SortSubCat": sortSubcat,
    };

    final filterParams = <String, dynamic>{};

    // Helpers
    void addIfValid(String key, dynamic value) {
      if (value != null && value.toString().trim().isNotEmpty) {
        filterParams[key] = value;
      }
    }

    void addArrayParam(String key, List<String>? values) {
      final list = values
          ?.map((e) => e.trim().toLowerCase())
          .where((e) => e.isNotEmpty && e != 'all')
          .toList();
      if (list != null && list.isNotEmpty) {
        filterParams[key] = list;
      }
    }

    // Single value filters
    addIfValid("Price", sortPrice);
    addIfValid("KiloMeter", sortKilo);
    addIfValid("Year", sortYear);
    addIfValid("Date", sortDate);
    addIfValid("IsRent", sortIsRent);

    if (sortminkillo != null && sortminkillo!.isNotEmpty) {
      filterParams["MinKilometers"] = int.tryParse(sortminkillo!) ?? 0;
    }
    if (sortmaxkillo != null && sortmaxkillo!.isNotEmpty) {
      filterParams["MaxKilometers"] = int.tryParse(sortmaxkillo!) ?? 100000;
    }

    if (sortTypingNumber != null) {
      filterParams["TypingNumder"] = sortTypingNumber;
    }

    if (globalsortminprice != null && globalsortminprice! >= 0) {
      filterParams["MinPrice"] = globalsortminprice;
    }
    if (globalsortmaxprice != null && globalsortmaxprice! >= 0) {
      filterParams["MaxPrice"] = globalsortmaxprice;
    }

    if (sortexportprice != null && sortexportprice! >= 0 && sortIsExport!) {
      filterParams["PriceForExport"] = sortexportprice;
    }

    if (sortRentType != null &&
        sortRentType!.any((e) => e.toLowerCase().trim() == 'daily')) {
      tempsortRentType = List.from(rentTypelist);
    } else {
      tempsortRentType = sortRentType;
    }

    // Array filters
    addArrayParam("SellingUAEOnly", sortSellingCountry);
    addArrayParam("PaymentMethod", sortpaymentmethod);
    addArrayParam("ModelYear", sortmodelyear);
    addArrayParam("SellingPriceasking", sortSellingPrice);
    addArrayParam("CarMake", sortCarMake);
    addArrayParam("CarModel", sortCarModel);
    addArrayParam("CarTrim", sortCarTrim);
    addArrayParam("Fuel", sortFuel);
    addArrayParam("Transmission", sortTransmission);
    addArrayParam("DriveSystem", sortDriveSystem);
    addArrayParam("Litters", sortLitters);
    addArrayParam("Cylinder", sortCylinder);
    addArrayParam("EngineAspirated", sortEngineAspirated);
    addArrayParam("MillageKm", sortMillageKm);
    addArrayParam("CarmakeOrigin", sortCarMakeOrigin);
    addArrayParam("RegionalSpecs", sortRegionalSpecs);
    addArrayParam("BodyCategory", sortBodyCategory);
    addArrayParam("SpecsTrim", sortSpecsTrim);
    addArrayParam("ExtColor", sortExtColor);
    addArrayParam("IntColor", sortIntColor);
    addArrayParam("SteeringSide", sortSteeringSide);
    addArrayParam("Doors", sortDoors);
    addArrayParam("Seats", sortSeats);
    addArrayParam("SunRoof", sortSunRoof);
    addArrayParam("ConversionBody", sortConversionBody);
    addArrayParam("MotorWord", sortMotorWord);
    addArrayParam("Warranty", sortWarranty);
    addArrayParam("PrimaryDamage", sortPrimaryDamage);
    addArrayParam("SecondaryDamage", sortSecondaryDamage);
    addArrayParam("LossType", sortLossType);
    addArrayParam("Sale", sortSale);
    addArrayParam("Keys", sortKeys);
    addArrayParam("Start", sortStart);
    addArrayParam("CurrentBid", sortCurrentBid);
    addArrayParam("ExportTo", sortExportTo);
    addArrayParam("RentType", tempsortRentType);
    addArrayParam("SubScriberType", sortSubscriberType);
    addArrayParam("SubScriberCity", sortSubscriberCity);

    final baseQueryParams = {...baseParams, ...filterParams};

    emit(PostsLoading());

    logger.i(
      'Request URL: ${ApiConstants.apiBaseUrl}${ApiConstants.filterSortOnPosts}',
    );
    logger.i('Request Params: $baseQueryParams');

    try {
      final List<Post> allPosts = [];
      int lastId = 0;
      bool hasMore = true;
      const int pageSize = 20;

      // 🔽 Loop through all pages until hasMore == false, so the full
      // result set is fetched instead of just the first 20 posts.
      while (hasMore) {
        final requestParams = {
          ...baseQueryParams,
          "lastId": lastId,
          "pageSize": pageSize,
        };

        final response = await dio.get(
          '${ApiConstants.apiBaseUrl}${ApiConstants.filterSortOnPosts}',
          queryParameters: requestParams,
          options: Options(
            validateStatus: (status) => status == 200 || status == 404,
          ),
        );

        if (response.statusCode == 404) {
          hasMore = false;
          break;
        }

        final data = response.data['result'];
        final List<Map<String, dynamic>> mapList =
            List<Map<String, dynamic>>.from(data);

        if (mapList.isEmpty) {
          hasMore = false;
          break;
        }

        allPosts.addAll(mapList.map((json) => Post.fromJson(json)));

        final pagination = response.data['pagination'];
        hasMore = pagination != null ? (pagination['hasMore'] ?? false) : false;
        lastId = pagination != null ? (pagination['lastId'] ?? lastId) : lastId;

        // Safety net in case the API ever returns hasMore:true without
        // actually advancing lastId (would otherwise loop forever).
        if (pagination == null) break;
      }

      postList = allPosts;

      // 🔽 Apply local sorting so both true/false work correctly
      int numCompare(num? a, num? b) => (a ?? 0).compareTo(b ?? 0);

      if (sortPrice != null) {
        postList!.sort((a, b) {
          final ap = a.post?.usedAndNew?.sellingPriceNumber ?? 0;
          final bp = b.post?.usedAndNew?.sellingPriceNumber ?? 0;
          return sortPrice! ? numCompare(ap, bp) : numCompare(bp, ap);
        });
      } else if (sortYear != null) {
        postList!.sort((a, b) {
          final ay = a.post?.modelYear ?? 0;
          final by = b.post?.modelYear ?? 0;
          return sortYear! ? numCompare(ay, by) : numCompare(by, ay);
        });
      } else if (sortKilo != null) {
        num parseKm(String? s) {
          if (s == null) return 0;
          final cleaned = s.replaceAll(RegExp(r'[^0-9.]'), '');
          return num.tryParse(cleaned) ?? 0;
        }

        postList!.sort((a, b) {
          final ak = parseKm(a.post?.millageKm);
          final bk = parseKm(b.post?.millageKm);
          return sortKilo! ? numCompare(ak, bk) : numCompare(bk, ak);
        });
      }

      emit(PostsSuccess(postList: postList!));
    } on DioException catch (e) {
      logger.w('Dio Error: ${e.message}');
      if (e.response != null) {
        logger.w('Response data: ${e.response?.data}');
      }
      emit(PostsFailed());
    } catch (e) {
      logger.w('Unexpected Error: ${e.toString()}');
      emit(PostsFailed());
    }
  }

  // Future<void> sortFilterAllField() async {
  //   // Create a map with the base parameters
  //   final baseParams = <String, dynamic>{
  //     "userId": uId,
  //     "businessGate": sortBusinessGate?.toLowerCase() ?? 'Sell',
  //     "conditionMotor": sortConditionMotor?.toLowerCase() ?? 'New',
  //     "SortMainCat": sortMiancat,   // جديد
  //     "SortSubCat": sortSubcat,
  //   };
  //
  //   // Create a map to collect all filter parameters
  //   final filterParams = <String, dynamic>{};
  //
  //   // Helper function to add single value parameters
  //   void addIfValid(String key, dynamic value) {
  //     if (value != null && value.toString().trim().isNotEmpty) {
  //       filterParams[key] = value;
  //     }
  //   }
  //
  //   // Helper function to add array parameters
  //   void addArrayParam(String key, List<String>? values) {
  //     if (values != null &&
  //         values.isNotEmpty &&
  //         !(values.length == 1 && values[0] == 'All')) {
  //       filterParams[key] = values;
  //     }
  //   }
  //
  //   // Add all single value filter parameters
  //   addIfValid("Price", sortPrice);
  //   addIfValid("KiloMeter", sortKilo);
  //   addIfValid("Year", sortYear);
  //   addIfValid("Date", sortDate);
  //   // addIfValid("IsExport", sortIsExport);
  //   // addIfValid("IsRent", sortIsRent);
  //
  //
  //   if (sortminkillo != null && sortminkillo!.isNotEmpty) {
  //     filterParams["MinKilometers"] = int.tryParse(sortminkillo!) ?? 0;
  //   }
  //   if (sortmaxkillo != null && sortmaxkillo!.isNotEmpty) {
  //     filterParams["MaxKilometers"] = int.tryParse(sortmaxkillo!) ?? 100000;
  //   }
  //
  //   // Add typing number if available
  //   if (sortTypingNumber != null) {
  //     filterParams["TypingNumder"] = sortTypingNumber;
  //   }
  //
  //   // Add all array filter parameters
  //   addArrayParam("ModelYear", sortmodelyear);
  //   addArrayParam("CarMake", sortCarMake);
  //   addArrayParam("CarModel", sortCarModel);
  //   addArrayParam("CarTrim", sortCarTrim);
  //   addArrayParam("Fuel", sortFuel);
  //   addArrayParam("Transmission", sortTransmission);
  //   addArrayParam("DriveSystem", sortDriveSystem);
  //   addArrayParam("Litters", sortLitters);
  //   addArrayParam("Cylinder", sortCylinder);
  //   addArrayParam("EngineAspirated", sortEngineAspirated);
  //   addArrayParam("MillageKm", sortMillageKm);
  //   addArrayParam("CarmakeOrigin", sortCarMakeOrigin);
  //   addArrayParam("RegionalSpecs", sortRegionalSpecs);
  //   addArrayParam("BodyCategory", sortBodyCategory);
  //   addArrayParam("SpecsTrim", sortSpecsTrim);
  //   addArrayParam("ExtColor", sortExtColor);
  //   addArrayParam("IntColor", sortIntColor);
  //   addArrayParam("SteeringSide", sortSteeringSide);
  //   addArrayParam("Doors", sortDoors);
  //   addArrayParam("Seats", sortSeats);
  //   addArrayParam("SunRoof", sortSunRoof);
  //   addArrayParam("ConversionBody", sortConversionBody);
  //   addArrayParam("MotorWord", sortMotorWord);
  //   addArrayParam("Warranty", sortWarranty);
  //   addArrayParam("SellingUAEOnly", sortSellingUAEOnly);
  //   addArrayParam("PrimaryDamage", sortPrimaryDamage);
  //   addArrayParam("SecondaryDamage", sortSecondaryDamage);
  //   addArrayParam("LossType", sortLossType);
  //   addArrayParam("Sale", sortSale);
  //   addArrayParam("Keys", sortKeys);
  //   addArrayParam("Start", sortStart);
  //   addArrayParam("CurrentBid", sortCurrentBid);
  //   addArrayParam("ExportTo", sortExportTo);
  //   // addArrayParam("RentType", sortRentType);
  //   addArrayParam("SubScriberType", sortSubscriberType);
  //   addArrayParam("SubScriberCity", sortSubscriberCity);
  //
  //   // Check if any actual filter parameter was selected
  //   if (filterParams.isEmpty) {
  //     // No filter was selected, emit a state to show a message to the user
  //     emit(NoFilterSelected());
  //     return;
  //   }
  //
  //   // Combine baseParams with filterParams for the API request
  //   final params = {...baseParams, ...filterParams};
  //
  //   emit(PostsLoading());
  //
  //   // Log the complete request for debugging
  //   logger.i(
  //       'Request URL: ${ApiConstants.apiBaseUrl}${ApiConstants.filterSortOnPosts}');
  //   logger.i('Request Params: $params');
  //
  //   try {
  //
  //     print('"CarMake", ${sortCarMake}');
  //     print('"sortCarModel", ${sortCarModel}');
  //     print('"sortCarTrim", ${sortCarTrim}');
  //
  //     final response = await dio.get(
  //       '${ApiConstants.apiBaseUrl}${ApiConstants.filterSortOnPosts}',
  //       queryParameters: params,
  //       options: Options(
  //         validateStatus: (status) => status == 200 || status == 404,
  //       ),
  //     );
  //
  //     if (response.statusCode == 200) {
  //       var data = response.data['result'];
  //       List<Map<String, dynamic>> mapList =
  //           List<Map<String, dynamic>>.from(data);
  //       postList = mapList.map((json) => Post.fromJson(json)).toList();
  //       emit(PostsSuccess(postList: postList!));
  //     } else if (response.statusCode == 404) {
  //       postList = [];
  //       emit(PostsSuccess(postList: postList!));
  //       logger.w('No posts found for the selected filters');
  //     } else {
  //       emit(PostsFailed());
  //       logger.w('API Error: ${response.statusCode}');
  //     }
  //   } on DioException catch (e) {
  //     logger.w('Dio Error: ${e.message}');
  //     if (e.response != null) {
  //       logger.w('Response data: ${e.response?.data}');
  //     }
  //     emit(PostsFailed());
  //   } catch (e) {
  //     logger.w('Unexpected Error: ${e.toString()}');
  //     emit(PostsFailed());
  //   }
  // }

  // ******************************** All Posts For sell  ******************************** \\
  Future AllSellPosts() async {
    emit(PostsLoading());
    await dio
        .get(
          '${ApiConstants.apiBaseUrl}${ApiConstants.getAllPosts}',
          queryParameters: {'UserId': uId},
        )
        .then((value) {
          logger.i(value.statusCode);
          if (value.statusCode == 200) {
            log("API Call =========>");
            logger.i(value.statusCode);

            var data = value.data['result'];
            List<Map<String, dynamic>> mapList =
                List<Map<String, dynamic>>.from(data);
            postList = mapList.map((json) => Post.fromJson(json)).toList();
            logger.i(postList![0].imageCarMake);
            emit(PostsSuccess(postList: postList!));
          } else {
            emit(PostsFailed());
            logger.w('API Error');
          }
        })
        .catchError((e) {
          if (e is DioException) {
            if (e.response!.statusCode == 400) {
              // Handle the 400 error explicitly
              logger.w(e.response!.data.toString());
              logger.w('API Response[400]==>>${e.response!.data['messages']}');
              emit(PostsFailed());
            } else {
              // Handle other errors
              logger.w('Error====>>>>>> ${e.message}');
              emit(PostsFailed());
            }
          } else {
            // Handle other exceptions
            logger.w('Error:=========>>>>>>> ${e.toString()}');
            emit(PostsFailed());
          }
        });
  }

  // ******************************** Sort Posts Price Aescending ******************************** \\
  Future sortPriceAesc() async {
    emit(PostsLoading());

    await dio
        .get(
          '${ApiConstants.apiBaseUrl}${ApiConstants.priceSortAesc}',
          queryParameters: {'UserId': uId},
        )
        .then((value) {
          if (value.statusCode == 200) {
            log("API Call =========>");
            var data = value.data['result'];
            List<Map<String, dynamic>> mapList =
                List<Map<String, dynamic>>.from(data);
            postList = mapList.map((json) => Post.fromJson(json)).toList();
            postList?.forEach((item) {
              if (item.post!.conditionMotor == 'new') {
                sellNew.add(item);
              } else if (item.post!.conditionMotor == 'used') {
                sellUsed.add(item);
              } else {
                sellDamage.add(item);
              }
            });
            emit(PostsSuccess(postList: postList!));
          } else {
            emit(PostsFailed());
            logger.w('API Error');
          }
        })
        .catchError((e) {
          if (e is DioException) {
            if (e.response!.statusCode == 400) {
              // Handle the 400 error explicitly
              logger.w(e.response!.data.toString());
              logger.w('API Response[400]==>>${e.response!.data['messages']}');
              emit(PostsFailed());
            } else {
              // Handle other errors
              logger.w('Error====>>>>>> ${e.message}');
              emit(PostsFailed());
            }
          } else {
            // Handle other exceptions
            logger.w('Error:=========>>>>>>> ${e.toString()}');
            emit(PostsFailed());
          }
        });
  }

  // ******************************** Sort Posts Price Descending ******************************** \\
  Future sortPriceDesc() async {
    emit(PostsLoading());

    await dio
        .get(
          '${ApiConstants.apiBaseUrl}${ApiConstants.priceSortDesc}',
          queryParameters: {'UserId': uId},
        )
        .then((value) {
          if (value.statusCode == 200) {
            log("API Call =========>");
            // var data = value.data;
            // postList = data['prices'];
            // listofOpinion = mapList.map((json) => Opinions.fromJson(json)).toList();
            var data = value.data['result'];
            List<Map<String, dynamic>> mapList =
                List<Map<String, dynamic>>.from(data);
            postList = mapList.map((json) => Post.fromJson(json)).toList();
            emit(PostsSuccess(postList: postList!));
          } else {
            emit(PostsFailed());
            logger.w('API Error');
          }
        })
        .catchError((e) {
          if (e is DioException) {
            if (e.response!.statusCode == 400) {
              // Handle the 400 error explicitly
              logger.w(e.response!.data.toString());
              logger.w('API Response[400]==>>${e.response!.data['messages']}');
              emit(PostsFailed());
            } else {
              // Handle other errors
              logger.w('Error====>>>>>> ${e.message}');
              emit(PostsFailed());
            }
          } else {
            // Handle other exceptions
            logger.w('Error:=========>>>>>>> ${e.toString()}');
            emit(PostsFailed());
          }
        });
  }

  // ******************************** Sort Posts Kilometers Aescending ******************************** \\
  Future sortKiloMetersAesc() async {
    emit(PostsLoading());

    await dio
        .get(
          '${ApiConstants.apiBaseUrl}${ApiConstants.kiloSortAesc}',
          queryParameters: {'UserId': uId},
        )
        .then((value) {
          if (value.statusCode == 200) {
            log("API Call =========>");
            // var data = value.data;
            // postList = data['prices'];
            // listofOpinion = mapList.map((json) => Opinions.fromJson(json)).toList();
            var data = value.data['result'];
            List<Map<String, dynamic>> mapList =
                List<Map<String, dynamic>>.from(data);
            postList = mapList.map((json) => Post.fromJson(json)).toList();
            emit(PostsSuccess(postList: postList!));
          } else {
            emit(PostsFailed());
            logger.w('API Error');
          }
        })
        .catchError((e) {
          if (e is DioException) {
            if (e.response!.statusCode == 400) {
              // Handle the 400 error explicitly
              logger.w(e.response!.data.toString());
              logger.w('API Response[400]==>>${e.response!.data['messages']}');

              emit(PostsFailed());
            } else {
              // Handle other errors
              logger.w('Error====>>>>>> ${e.message}');
              emit(PostsFailed());
            }
          } else {
            // Handle other exceptions
            log('Error:=========>>>>>>> ${e.toString()}');
            emit(PostsFailed());
          }
        });
  }

  // ******************************** Sort Posts Kilometers Descending ******************************** \\
  Future sortKiloMetersDesc() async {
    emit(PostsLoading());

    await dio
        .get(
          '${ApiConstants.apiBaseUrl}${ApiConstants.kiloSortDesc}',
          queryParameters: {'UserId': uId},
        )
        .then((value) {
          if (value.statusCode == 200) {
            log("API Call =========>");
            // var data = value.data;
            // postList = data['prices'];
            // listofOpinion = mapList.map((json) => Opinions.fromJson(json)).toList();
            final data = value.data['result'];
            List<Map<String, dynamic>> mapList =
                List<Map<String, dynamic>>.from(data);
            postList = mapList.map((json) => Post.fromJson(json)).toList();
            emit(PostsSuccess(postList: postList!));
          } else {
            emit(PostsFailed());
            logger.w('API Error');
          }
        })
        .catchError((e) {
          if (e is DioException) {
            if (e.response!.statusCode == 400) {
              // Handle the 400 error explicitly
              logger.w(e.response!.data.toString());
              logger.w('API Response[400]==>>${e.response!.data['messages']}');
              emit(PostsFailed());
            } else {
              // Handle other errors
              logger.w('Error====>>>>>> ${e.message}');
              emit(PostsFailed());
            }
          } else {
            // Handle other exceptions
            logger.w('Error:=========>>>>>>> ${e.toString()}');
            emit(PostsFailed());
          }
        });
  }

  // ******************************** Sort Posts Date Time Aescending ******************************** \\
  Future sortDateAesc() async {
    emit(PostsLoading());

    await dio
        .get(
          '${ApiConstants.apiBaseUrl}${ApiConstants.dateSortAesc}',
          queryParameters: {'UserId': uId},
        )
        .then((value) {
          if (value.statusCode == 200) {
            log("API Call =========>");
            // var data = value.data;
            // postList = data['prices'];
            // listofOpinion = mapList.map((json) => Opinions.fromJson(json)).toList();
            var data = value.data['result'];
            List<Map<String, dynamic>> mapList =
                List<Map<String, dynamic>>.from(data);
            postList = mapList.map((json) => Post.fromJson(json)).toList();
            emit(PostsSuccess(postList: postList!));
          } else {
            emit(PostsFailed());
            logger.w('API Error');
          }
        })
        .catchError((e) {
          if (e is DioException) {
            if (e.response!.statusCode == 400) {
              // Handle the 400 error explicitly
              logger.w(e.response!.data.toString());
              logger.w('API Response[400]==>>${e.response!.data['messages']}');
              emit(PostsFailed());
            } else {
              // Handle other errors
              logger.w('Error====>>>>>> ${e.message}');
              emit(PostsFailed());
            }
          } else {
            // Handle other exceptions
            logger.w('Error:=========>>>>>>> ${e.toString()}');
            emit(PostsFailed());
          }
        });
  }

  // ******************************** Sort Posts Date Time Descending ******************************** \\
  Future sortDateDesc() async {
    emit(PostsLoading());

    await dio
        .get(
          '${ApiConstants.apiBaseUrl}${ApiConstants.dateSortDesc}',
          queryParameters: {'UserId': uId},
        )
        .then((value) {
          if (value.statusCode == 200) {
            log("API Call =========>");
            // var data = value.data;
            // postList = data['prices'];
            // listofOpinion = mapList.map((json) => Opinions.fromJson(json)).toList();
            var data = value.data['result'];
            List<Map<String, dynamic>> mapList =
                List<Map<String, dynamic>>.from(data);
            postList = mapList.map((json) => Post.fromJson(json)).toList();
            emit(PostsSuccess(postList: postList!));
          } else {
            emit(PostsFailed());
            logger.w('API Error');
          }
        })
        .catchError((e) {
          if (e is DioException) {
            if (e.response!.statusCode == 400) {
              // Handle the 400 error explicitly
              logger.w(e.response!.data.toString());
              logger.w('API Response[400]==>>${e.response!.data['messages']}');
              emit(PostsFailed());
            } else {
              // Handle other errors
              logger.w('Error====>>>>>> ${e.message}');
              emit(PostsFailed());
            }
          } else {
            // Handle other exceptions
            logger.w('Error:=========>>>>>>> ${e.toString()}');
            emit(PostsFailed());
          }
        });
  }

  // ******************************** Sort Posts Using Model Year Aescending ******************************** \\
  Future sortModelYearAesc() async {
    emit(PostsLoading());

    await dio
        .get(
          '${ApiConstants.apiBaseUrl}${ApiConstants.modelSortAesc}',
          queryParameters: {'UserId': uId},
        )
        .then((value) {
          if (value.statusCode == 200) {
            log("API Call =========>");

            var data = value.data['result'];
            List<Map<String, dynamic>> mapList =
                List<Map<String, dynamic>>.from(data);
            postList = mapList.map((json) => Post.fromJson(json)).toList();
            emit(PostsSuccess(postList: postList!));
          } else {
            emit(PostsFailed());
            logger.w('API Error');
          }
        })
        .catchError((e) {
          if (e is DioException) {
            if (e.response!.statusCode == 400) {
              // Handle the 400 error explicitly
              log(e.response!.data.toString());
              log('API Response[400]==>>${e.response!.data['messages']}');
              emit(PostsFailed());
            } else {
              // Handle other errors
              logger.w('Error====>>>>>> ${e.message}');
              emit(PostsFailed());
            }
          } else {
            // Handle other exceptions
            logger.w('Error:=========>>>>>>> ${e.toString()}');
            emit(PostsFailed());
          }
        });
  }

  // ******************************** Sort Posts UsingModel Year Descending ******************************** \\
  Future sortModelYearDesc() async {
    emit(PostsLoading());
    await dio
        .get(
          '${ApiConstants.apiBaseUrl}${ApiConstants.modelSortDesc}',
          queryParameters: {'UserId': uId},
        )
        .then((value) {
          if (value.statusCode == 200) {
            log("API Call =========>");
            // var data = value.data;
            // postList = data['prices'];
            // listofOpinion = mapList.map((json) => Opinions.fromJson(json)).toList();
            var data = value.data['result'];
            List<Map<String, dynamic>> mapList =
                List<Map<String, dynamic>>.from(data);
            postList = mapList.map((json) => Post.fromJson(json)).toList();
            // log('post List ${postList![0].age.toString()}');
            emit(PostsSuccess(postList: postList!));
          } else {
            emit(PostsFailed());
            logger.w('API Error');
          }
        })
        .catchError((e) {
          if (e is DioException) {
            if (e.response!.statusCode == 400) {
              // Handle the 400 error explicitly
              logger.w(e.response!.data.toString());
              logger.w('API Response[400]==>>${e.response!.data['messages']}');
              emit(PostsFailed());
            } else {
              // Handle other errors
              logger.w('Error====>>>>>> ${e.message}');
              emit(PostsFailed());
            }
          } else {
            // Handle other exceptions
            logger.w('Error:=========>>>>>>> ${e.toString()}');
            emit(PostsFailed());
          }
        });
  }

  // ******************************** Filter All ******************************** \\
  Future filterOnPost({
    String? carMake,
    String? carModel,
    String? carTrim,
    String? modelYear,
    String? fuel,
    String? transmission,
    String? driveSystem,
    String? litters,
    String? cylinder,
    String? engineAspirated,
    String? millageKm,
    double? millageMill,
    String? carMakeOrigin,
    String? regionalSpecs,
    String? bodyCategory,
    String? specsTrim,
    String? extColor,
    String? intColor,
    String? steeringSide,
    String? doors,
    String? seats,
    String? sunRoof,
    String? panorama,
    String? conversionBody,
    String? motorWord,
    String? warranty,
    String? sellingUAEOnly,
    String? paymentMethod,
    double? sellingPriceNumber,
    double? monthlyPriceNumber,
  }) async {
    emit(PostsLoading());
    await dio
        .get(
          '${ApiConstants.apiBaseUrl}${ApiConstants.modelSortDesc}',
          queryParameters: {
            'UserId': uId,
            'CarMake': carMake,
            'CarModel': carModel,
            'CarTrim': carTrim,
            'ModelYear': modelYear,
            'Fuel': fuel,
            'Transmission': transmission,
            'DriveSystem': driveSystem,
            'Litters': litters,
            'Cylinder': cylinder,
            'EngineAspirated': engineAspirated,
            'MillageKm': millageKm,
            'MillageMill': millageMill,
            'CarmakeOrigin': carMakeOrigin,
            'RegionalSpecs': regionalSpecs,
            'BodyCategory': bodyCategory,
            'SpecsTrim': specsTrim,
            'ExtColor': extColor,
            'IntColor': intColor,
            'SteeringSide': steeringSide,
            'Doors': doors,
            'Seats': seats,
            'SunRoof': sunRoof,
            'Panorama': panorama,
            'ConversionBody': conversionBody,
            'MotorWord': motorWord,
            'Warranty': warranty,
            'SellingUAEOnly': sellingUAEOnly,
            'PaymentMethod': paymentMethod,
            'SellingPriceNumber': sellingPriceNumber,
            'MonthlyPriceNumder': monthlyPriceNumber,
          },
        )
        .then((value) {
          if (value.statusCode == 200) {
            log("API Call =========>");
            var data = value.data['result'];
            List<Map<String, dynamic>> mapList =
                List<Map<String, dynamic>>.from(data);
            postList = mapList.map((json) => Post.fromJson(json)).toList();
            emit(PostsSuccess(postList: postList!));
          } else {
            emit(PostsFailed());
            logger.w('API Error');
          }
        })
        .catchError((e) {
          if (e is DioException) {
            if (e.response!.statusCode == 400) {
              logger.w(e.response!.data.toString());
              logger.w('API Response[400]==>>${e.response!.data['messages']}');
              emit(PostsFailed());
            } else {
              logger.w('Error====>>>>>> ${e.message}');
              emit(PostsFailed());
            }
          } else {
            logger.w('Error:=========>>>>>>> ${e.toString()}');
            emit(PostsFailed());
          }
        });
  }
}
