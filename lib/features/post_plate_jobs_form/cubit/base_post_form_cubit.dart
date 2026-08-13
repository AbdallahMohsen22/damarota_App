import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/cache_helper.dart';
import '../../../core/shared_constants.dart';
import '../../post/model/post_model.dart';
import '../../posts/variable/add&update.dart' as globals;
import '../data/post_type_config.dart';
import 'post_form_state.dart';

/// Base cubit containing ALL shared form fields, update methods,
/// dropdown list references, and collectPostData() logic.
///
/// Both [AddPostFormCubit] and [EditPostFormCubit] extend this.
abstract class BasePostFormCubit extends Cubit<PostFormState> {
  BasePostFormCubit() : super(PostFormInitialState());

  // ═══════════════════════════════════════════════════════════
  //  FORM FIELD VALUES
  // ═══════════════════════════════════════════════════════════

  // Brand
  String? carMakeValue;
  // ✅ NEW: car make logo image path, stored when the user picks a make
  // from the bottom sheet, used to fill Post.imageCarMake so the
  // preview screen (and CarDetails) show the make icon.
  String? carMakeImageValue;
  String? carModelValue;
  String? carTrimValue;
  String? modelYearValue;

  // Technical
  String? fuelValue;
  String? transmissionValue;
  String? driveSystemValue;
  String? littersValue;
  String? cylinderValue;
  String? engineAspiratedValue;
  String? kilometresValue;
  String? carConditionValue;

  // Specification
  String? carMakeOriginValue;
  String? regionalSpecsValue;
  String? bodyTypeValue;
  String? specsTrimValue;
  String? intColorValue;
  String? extColorValue;
  String? steeringSideValue;
  String? doorsValue;
  String? seatsValue;
  String? sunRoofValue;
  String? conversationBodyValue;
  String? motorWorldValue;

  // Price - selling
  String? sellingPriceAsking;
  String? sellingPriceValue;
  double? sellingPrice;

  // Price - monthly
  String? monthlyPriceAsking;
  String? monthlyPriceValue;
  double? monthlyPrice;

  // Price - export
  String? exportPriceAsking;
  String? exportPriceValue;
  double? exportPrice;
  List<String>? exportToValue;
  bool? isExport;

  // Price - other
  String? warrantyValue;
  String? sellingCountryValue;
  String? paymentMethodValue;
  String? locationValue;

  // Rent
  String? rentTypeValue;
  String? rentTypePriceAsking;
  String? rentTypePriceValue;

  // Damage
  List<String> primaryValues = [];
  List<String> secondaryValues = [];
  String? loseTypeValue;
  String? startValue;
  String? saleValue;
  String? keysValue;

  // Category IDs
  int? mainCategoryId;
  int? subCategoryId;

  // ✅ NEW: Member/profile fields used ONLY to build an accurate
  // Post.user for the preview screen. Populated once via
  // [setUserInfo] (called from the screen after GetProfileCubit
  // loads the real profile). Never sent to the server — the server
  // already knows who the poster is from the auth token/uId.
  String? memberFirstName;
  String? memberLastName;
  String? memberFirstNameArabic;
  String? memberLastNameArabic;
  String? memberCity;
  String? memberSubscriberType;
  String? memberLatitude;
  String? memberLongitude;
  bool? memberIsVerifiedSeller;
  String? memberBusinessZone;
  String? memberImageLogo;

  // Controllers
  TextEditingController? kmOrMileController = TextEditingController();
  TextEditingController? sellingPriceNumberController = TextEditingController();
  TextEditingController? monthlyPriceNumberController = TextEditingController();
  TextEditingController? exportPriceNumberController = TextEditingController();
  TextEditingController? rentTypePriceNumberController =
      TextEditingController();
  TextEditingController? phoneController = TextEditingController();
  TextEditingController? whatsAppController = TextEditingController();
  TextEditingController? locationValueController = TextEditingController();
  TextEditingController typingNumberController = TextEditingController();

  // ═══════════════════════════════════════════════════════════
  //  UPDATE METHODS
  // ═══════════════════════════════════════════════════════════

  // ✅ FIX: now also accepts the make's logo image URL so we can show
  // the car make icon in the preview (Post.imageCarMake). Callers that
  // don't pass imageUrl keep working exactly as before.
  void updateCarMakeValue(String? value, {String? imageUrl}) {
    carMakeValue = value;
    if (imageUrl != null && imageUrl.isNotEmpty) {
      carMakeImageValue = imageUrl;
    }
    _syncToGlobals();
  }

  void updateCarModelValue(String? value) {
    carModelValue = value;
    _syncToGlobals();
  }

  void updateCarTrimValue(String? value) {
    carTrimValue = value;
    _syncToGlobals();
  }

  void updateModelYear(String? value) {
    modelYearValue = value;
    _syncToGlobals();
  }

  void updateFuelValue(String? value) {
    fuelValue = value;
    _syncToGlobals();
    emit(
      buildState(),
    ); // needed to rebuild UI — hides Engine Aspirated/Litters/Cylinder for Electric
  }

  void updateTransmissionValue(String? value) {
    transmissionValue = value;
    _syncToGlobals();
  }

  void updateDriveSystemValue(String? value) {
    driveSystemValue = value;
    _syncToGlobals();
  }

  void updateLittersValue(String? value) {
    littersValue = value;
    _syncToGlobals();
  }

  void updateCarCondition(String? value) {
    carConditionValue = value;
    _syncToGlobals();
    emit(buildState());
  }

  // --- Contact Section Variables ---
  String? phoneValue;
  String? whatsAppValue;

  void updatePhone(String? value) {
    phoneValue = value;
    if (value != null) {
      phoneController?.text = value;
    }
    _syncToGlobals();
  }

  void updateWhatsApp(String? value) {
    whatsAppValue = value;
    if (value != null) {
      whatsAppController?.text = value;
    }
    _syncToGlobals();
  }

  void updateCylinderValue(String? value) {
    cylinderValue = value;
    _syncToGlobals();
  }

  void updateEngineAspiratedValue(String? value) {
    engineAspiratedValue = value;
    _syncToGlobals();
  }

  void updateKilometresValue(String? value) {
    kilometresValue = value;
    _syncToGlobals();
  }

  void updateBodyType(String? newValue) {
    if (newValue == null || newValue.trim().isEmpty) {
      bodyTypeValue = null;
    } else {
      bodyTypeValue = newValue;
    }
    _syncToGlobals();
  }

  void updateMotorWorld(String? value) {
    motorWorldValue = value;
    _syncToGlobals();
  }

  void updateCarMakeOrigin(String? value) {
    carMakeOriginValue = value;
    _syncToGlobals();
  }

  void updateRegionalSpecs(String? value) {
    regionalSpecsValue = value;
    _syncToGlobals();
  }

  void updateSpecsTrim(String? value) {
    specsTrimValue = value;
    _syncToGlobals();
  }

  void updateIntColor(String? value) {
    intColorValue = value;
    _syncToGlobals();
  }

  void updateExtColor(String? value) {
    extColorValue = value;
    _syncToGlobals();
  }

  void updateSteeringSide(String? value) {
    steeringSideValue = value;
    _syncToGlobals();
  }

  void updateDoors(String? value) {
    doorsValue = value;
    _syncToGlobals();
  }

  void updateSeats(String? value) {
    seatsValue = value;
    _syncToGlobals();
  }

  void updateSunRoof(String? value) {
    sunRoofValue = value;
    _syncToGlobals();
  }

  void updateConversationBody(String? value) {
    conversationBodyValue = value;
    _syncToGlobals();
  }

  void updateLocationValue(String? value) {
    locationValue = value;
    _syncToGlobals();
    emit(buildState());
  }

  void updateSellingPriceAsking(String? value) {
    sellingPriceAsking = value;
    _syncToGlobals();
    emit(buildState());
  }

  void updateSellingPrice(String? value) {
    sellingPriceValue = value;
    sellingPrice = double.tryParse(sellingPriceValue ?? '0') ?? 0.0;
    _syncToGlobals();
  }

  void updateMonthlyPriceAsking(String? value) {
    monthlyPriceAsking = value;
    _syncToGlobals();
    emit(buildState());
  }

  void updateMonthlyPrice(String? value) {
    monthlyPriceValue = value;
    monthlyPrice = double.tryParse(monthlyPriceValue ?? '0') ?? 0.0;
    _syncToGlobals();
  }

  void updateExportPriceAsking(String? value) {
    exportPriceAsking = value;
    _syncToGlobals();
    emit(buildState());
  }

  void updateExportPrice(String? value) {
    exportPriceValue = value;
    exportPrice = double.tryParse(exportPriceValue ?? '0') ?? 0.0;
    _syncToGlobals();
  }

  void updateExportTo(List<String> selectedValues) {
    exportToValue = selectedValues;
    _syncToGlobals();
    emit(buildState());
  }

  void updateRentTypeValue(String? value) {
    rentTypeValue = value;
    _syncToGlobals();
    emit(buildState());
  }

  void updateRentTypePriceAsking(String? value) {
    rentTypePriceAsking = value;
    _syncToGlobals();
    emit(buildState());
  }

  void updateRentTypePriceValue(String? value) {
    rentTypePriceValue = value;
    _syncToGlobals();
  }

  void updateWarranty(String? value) {
    warrantyValue = value;
    _syncToGlobals();
    emit(buildState());
  }

  void updateSellingCountry(String? value) {
    sellingCountryValue = value;
    _syncToGlobals();
    emit(buildState());
  }

  void updatePaymentMethod(String? value) {
    paymentMethodValue = value;
    _syncToGlobals();
    emit(buildState());
  }

  // ✅ NEW: called once from the screen after the real profile loads
  // (GetProfileCubit) so the preview can render a real user block
  // instead of empty/null fields. Safe to call multiple times.
  void setUserInfo({
    String? firstName,
    String? lastName,
    String? firstNameArabic,
    String? lastNameArabic,
    String? city,
    String? subscriberType,
    String? latitude,
    String? longitude,
    bool? isVerifiedSeller,
    String? businessZone,
    String? imageLogo,
  }) {
    memberFirstName = firstName;
    memberLastName = lastName;
    memberFirstNameArabic = firstNameArabic;
    memberLastNameArabic = lastNameArabic;
    memberCity = city;
    memberSubscriberType = subscriberType;
    memberLatitude = latitude;
    memberLongitude = longitude;
    memberIsVerifiedSeller = isVerifiedSeller;
    memberBusinessZone = businessZone;
    if (imageLogo != null && imageLogo.isNotEmpty) {
      memberImageLogo = imageLogo;
    }
    emit(buildState());
  }

  // ═══════════════════════════════════════════════════════════
  //  COLLECT POST DATA (for preview)
  // ═══════════════════════════════════════════════════════════

  /// Override in subclass to provide images list.
  List<String> getImagePaths();

  Post collectPostData() {
    final isDamage = carConditionValue == 'Damage';
    final isRent = profileBusinessCity == 'Rental';
    final isExportFlag =
        exportToValue != null &&
        exportToValue!.isNotEmpty &&
        exportPriceValue != null;

    final sellingPriceNum = double.tryParse(sellingPriceValue ?? '0') ?? 0.0;
    final monthlyPriceNum = double.tryParse(monthlyPriceValue ?? '0') ?? 0.0;

    // ── Rent-specific price remap — MUST mirror the same remap done in
    // AddPostFormCubit.uploadPost()/EditPostFormCubit's upload logic, or
    // the preview will show the wrong price row(s) for rental posts. ──
    // UI "Daily Price" field writes into monthlyPriceAsking/monthlyPrice.
    // UI "Price (Weekly/Monthly/Yearly)" field writes into
    // rentTypePriceAsking/rentTypePriceValue.
    // Server (and preview) expect: SellingPriceNumber/asking = daily
    // price, MonthlyPriceNumder/asking = rent-type price.
    final bool monthlyIsAddPrice =
        monthlyPriceAsking == 'Typing...' || monthlyPriceAsking == 'Add price';
    final String rentSellingPriceAsking = monthlyPriceAsking ?? 'Asking';
    final double rentSellingPriceNumber = monthlyIsAddPrice
        ? (monthlyPrice ?? 0.0)
        : 0.0;

    final bool rentTypeIsAddPrice =
        rentTypePriceAsking == 'Typing...' ||
        rentTypePriceAsking == 'Add price';
    final double rentTypePriceNum =
        double.tryParse(rentTypePriceValue ?? '') ?? 0.0;
    final String rentMonthlyPriceAsking = rentTypePriceAsking ?? 'Asking';
    final double rentMonthlyPriceNumber = rentTypeIsAddPrice
        ? rentTypePriceNum
        : 0.0;

    return Post(
      // ✅ FIX: was never set -> car make icon in preview stayed empty.
      imageCarMake: carMakeImageValue,
      // ✅ FIX: preview used to build a near-empty User (only id/userName/
      // imageLogo/businessGate/businessCity), which is why the member
      // block in PostHeader rendered as an empty line + "null | null".
      // Now we fill it from the real profile via memberXxx fields.
      user: User(
        id: uId,
        userName: CacheHelper.getData(key: 'userName'),
        firstName: memberFirstName,
        lastName: memberLastName,
        firstNameArabic: memberFirstNameArabic,
        lastNameArabic: memberLastNameArabic,
        imageLogo:
            memberImageLogo ??
            (CacheHelper.getData(key: 'imageLogo') ??
                    GlobalCacheHelper.getData('imageLogo'))
                ?.toString(),
        city: memberCity,
        subscriberType: memberSubscriberType,
        latitude: memberLatitude,
        longitude: memberLongitude,
        isVerifiedSeller: memberIsVerifiedSeller,
        businessZone: memberBusinessZone,
        businessGate: profileBusinessGate,
        businessCity: profileBusinessCity,
      ),
      post: Post_info(
        mainCategoryId: mainCategoryId,
        subCategoryId: subCategoryId,
        images: getImagePaths(),
        countView: 10000,
        carMake: carMakeValue,
        carModel: carModelValue,
        carTrim: carTrimValue,
        modelYear: double.tryParse(modelYearValue ?? '0'),
        fuel: fuelValue,
        transmission: transmissionValue,
        driveSystem: driveSystemValue,
        litters: littersValue,
        cylinder: cylinderValue,
        engineAspirated: engineAspiratedValue,
        millageKm: kilometresValue,
        millageMill: carConditionValue == 'New'
            ? 0.0
            : (kmOrMileController?.text.trim().isEmpty ?? true)
            ? 0.0
            : (kmOrMileController!.text.trim().toLowerCase() == 'zero'
                  ? 0.0
                  : double.tryParse(kmOrMileController!.text) ?? 0.0),
        createdAt: DateTime.now().toIso8601String(),
        carmakeOrigin: carMakeOriginValue ?? 'Rent',
        regionalSpecs: regionalSpecsValue ?? 'Rent',
        bodyCategory: bodyTypeValue,
        specsTrim: specsTrimValue ?? 'Rent',
        extColor: extColorValue,
        intColor: intColorValue,
        steeringSide: steeringSideValue ?? 'Rent',
        doors: doorsValue,
        seats: seatsValue,
        sunRoof: sunRoofValue,
        conversionBody: conversationBodyValue,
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
                secondaryDamage: secondaryValues,
                lossType: loseTypeValue,
                sale: saleValue,
                keys: keysValue,
                start: startValue,
                currentBid:
                    (sellingPriceAsking == 'Typing...' ||
                        sellingPriceAsking == 'Add price')
                    ? sellingPriceNum.toString()
                    : '0',
                asking: sellingPriceAsking,
                typingNumder:
                    (sellingPriceAsking == 'Typing...' ||
                        sellingPriceAsking == 'Add price')
                    ? sellingPriceNum
                    : 0.0,
              )
            : null,
        usedAndNew: !isDamage
            ? UsedAndNew(
                warranty: warrantyValue,
                sellingUAEOnly: sellingCountryValue,
                paymentMethod: paymentMethodValue,
                sellingPriceasking: isRent
                    ? rentSellingPriceAsking
                    : sellingPriceAsking,
                sellingPriceNumber: isRent
                    ? rentSellingPriceNumber
                    : (sellingPriceAsking == 'Typing...'
                          ? sellingPriceNum
                          : 0.0),
                monthlyPriceasking: isRent
                    ? rentMonthlyPriceAsking
                    : monthlyPriceAsking,
                monthlyPriceNumder: isRent
                    ? rentMonthlyPriceNumber
                    : ((monthlyPriceAsking == 'Typing...' ||
                              monthlyPriceAsking == 'Add price')
                          ? monthlyPriceNum
                          : 0.0),
              )
            : null,
        auctionUsed:
            (profileBusinessGate == 'Auction' && carConditionValue == 'Used')
            ? AuctionUsed(sale: saleValue, keys: keysValue, start: startValue)
            : null,
        isRent: isRent,
        rentType: isRent ? [rentTypeValue ?? ''] : null,
        isExport: isExportFlag,
        exportTo: isExportFlag ? exportToValue : null,
        priceForExport: isExportFlag
            ? double.tryParse(exportPriceValue ?? '0') ?? 0.0
            : null,
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  //  VALIDATION
  // ═══════════════════════════════════════════════════════════

  bool _isEmpty(String? value) => value == null || value.trim().isEmpty;

  /// Returns a list of missing field names for non-FormField widgets
  /// (brand bottom sheets, contact, damage multi-select, etc.).
  /// FormField-based widgets (CustomDropdown) are validated via formKey.validate().
  List<String> validateAllFields(String postType) {
    final config =
        PostTypeConfig.getPostTypeConfig(postType)['addPost']
            as Map<String, dynamic>;
    final highlightsConfig = config['highlights'] as Map<String, dynamic>;
    final priceConfig = config['price'] as Map<String, dynamic>;
    final missing = <String>[];

    // Brand (always required)
    if (_isEmpty(carMakeValue)) missing.add('Car Make');
    if (_isEmpty(carModelValue)) missing.add('Car Model');
    if (_isEmpty(carTrimValue)) missing.add('Car Trim');
    if (_isEmpty(modelYearValue)) missing.add('Model Year');

    // Contact (always required)
    if (phoneController?.text.trim().isEmpty ?? true) missing.add('Phone');
    if (whatsAppController?.text.trim().isEmpty ?? true) {
      missing.add('WhatsApp');
    }

    if (highlightsConfig['sellingCountry'] == true &&
        _isEmpty(sellingCountryValue)) {
      missing.add('Selling Country');
    }

    // Damage fields
    if (highlightsConfig['damages'] == true) {
      if (_isEmpty(loseTypeValue)) missing.add('Loss Type');
      // if (highlightsConfig['showPrimarySecondaryDamage'] == true) {
      //   if (primaryValues.isEmpty) missing.add('Primary Damage');
      //   if (secondaryValues.isEmpty) missing.add('Secondary Damage');
      // }
    }

    // Price - conditional
    if (priceConfig['paymentMethod'] == true && _isEmpty(paymentMethodValue)) {
      missing.add('Payment Method');
    }
    if (priceConfig['rentType'] == true && _isEmpty(rentTypeValue)) {
      missing.add('Rent Type');
    }

    // Price asking selections
    if (priceConfig['uaePrice'] == true && _isEmpty(sellingPriceAsking)) {
      missing.add('Selling Price');
    }
    if (priceConfig['currentBid'] == true && _isEmpty(sellingPriceAsking)) {
      missing.add('Current Bid');
    }
    if (priceConfig['dailyPrice'] == true && _isEmpty(rentTypePriceAsking)) {
      missing.add('Daily Price');
    }

    return missing;
  }

  // ═══════════════════════════════════════════════════════════
  //  RESET
  // ═══════════════════════════════════════════════════════════

  void resetLocalVariables() {
    carMakeValue = null;
    carMakeImageValue = null;
    carModelValue = null;
    carTrimValue = null;
    modelYearValue = null;
    fuelValue = null;
    transmissionValue = null;
    driveSystemValue = null;
    littersValue = null;
    cylinderValue = null;
    engineAspiratedValue = null;
    kilometresValue = null;
    carConditionValue = null;
    carMakeOriginValue = null;
    regionalSpecsValue = null;
    bodyTypeValue = null;
    specsTrimValue = null;
    intColorValue = null;
    extColorValue = null;
    steeringSideValue = null;
    doorsValue = null;
    seatsValue = null;
    sunRoofValue = null;
    conversationBodyValue = null;
    motorWorldValue = null;
    sellingPriceAsking = null;
    sellingPriceValue = null;
    sellingPrice = 0.0;
    monthlyPriceAsking = null;
    monthlyPriceValue = null;
    monthlyPrice = 0.0;
    exportPriceAsking = null;
    exportPriceValue = null;
    exportPrice = 0.0;
    exportToValue = null;
    isExport = null;
    warrantyValue = null;
    sellingCountryValue = null;
    paymentMethodValue = null;
    locationValue = null;
    rentTypeValue = null;
    primaryValues.clear();
    secondaryValues.clear();
    loseTypeValue = null;
    startValue = null;
    saleValue = null;
    keysValue = null;

    kmOrMileController?.clear();
    sellingPriceNumberController?.clear();
    monthlyPriceNumberController?.clear();
    exportPriceNumberController?.clear();
    phoneController?.clear();
    whatsAppController?.clear();
    locationValueController?.clear();
    typingNumberController.clear();
  }

  // ═══════════════════════════════════════════════════════════
  //  BRIDGE: Sync cubit fields -> globals (for backward compat)
  // ═══════════════════════════════════════════════════════════

  /// Syncs cubit field values to the legacy global variables in
  /// add&update.dart so that widgets still reading globals keep working.
  void _syncToGlobals() {
    globals.carMakeValue = carMakeValue;
    globals.carModelValue = carModelValue;
    globals.carTrimValue = carTrimValue;
    globals.modelYearValue = modelYearValue;
    globals.fuelValue = fuelValue;
    globals.transmissionValue = transmissionValue;
    globals.driveSystemValue = driveSystemValue;
    globals.littersValue = littersValue;
    globals.cylinderValue = cylinderValue;
    globals.engineAspiratedValue = engineAspiratedValue;
    globals.kilometresValue = kilometresValue;
    globals.carConditionValue = carConditionValue;
    globals.carMakeOriginValue = carMakeOriginValue;
    globals.regionalSpecsValue = regionalSpecsValue;
    globals.bodyTypeValue = bodyTypeValue;
    globals.bodyType = bodyTypeValue;
    globals.specsTrimValue = specsTrimValue;
    globals.IntColorValue = intColorValue;
    globals.ExtColorValue = extColorValue;
    globals.steeringSideValue = steeringSideValue;
    globals.doorsValue = doorsValue;
    globals.seatsValue = seatsValue;
    globals.sunRoofValue = sunRoofValue;
    globals.ConversationBodyValue = conversationBodyValue;
    globals.motorWorldValue = motorWorldValue;
    globals.postMotorWorld = motorWorldValue;
    globals.warrantyValue = warrantyValue;
    globals.sellingCountryValue = sellingCountryValue;
    globals.paymentMethodValue = paymentMethodValue;
    globals.locationValue = locationValue;
    globals.sellingPriceAsking = sellingPriceAsking;
    globals.sellingPriceValue = sellingPriceValue;
    globals.monthlyPriceAsking = monthlyPriceAsking;
    globals.monthlyPriceValue = monthlyPriceValue;
    globals.exportToValue = exportToValue;
    globals.priceForExportValue = exportPriceValue;
    globals.priceForExporAsking = exportPriceAsking;
    globals.primaryValues = primaryValues;
    globals.secondaryValue = secondaryValues;
    globals.loseTypeValue = loseTypeValue;
    globals.startValue = startValue;
    globals.saleValue = saleValue;
    globals.keysValue = keysValue;
    globals.isexport = isExport;

    // Sync controllers
    globals.kmOrMileController = kmOrMileController;
    globals.sellingPriceNumberController = sellingPriceNumberController;
    globals.monthlyPriceNumberController = monthlyPriceNumberController;
    globals.exportPriceNumberController = exportPriceNumberController;
    globals.phoneController = phoneController;
    globals.whatsAppController = whatsAppController;
    globals.locationValueController = locationValueController;
    globals.typingNumberController = typingNumberController;
  }

  void updateKeysValue(String? value) {
    keysValue = value;
    _syncToGlobals();
    emit(buildState());
  }

  void updateLoseTypeValue(String? value) {
    loseTypeValue = value;
    _syncToGlobals();
    emit(buildState());
  }

  void updateStartValue(String? value) {
    startValue = value;
    _syncToGlobals();
    emit(buildState());
  }

  void updateSaleValue(String? value) {
    saleValue = value;
    _syncToGlobals();
    emit(buildState());
  }

  void updatePrimaryValues(List<String> values) {
    primaryValues = values;
    _syncToGlobals();
    emit(buildState());
  }

  void updateSecondaryValues(List<String> values) {
    secondaryValues = values;
    _syncToGlobals();
    emit(buildState());
  }

  /// Override this in subclasses to emit specific states (like AddPostFormState).
  PostFormState buildState() => PostFormFieldUpdated();

  /// Pull current global values into the cubit (useful after external code
  /// like filter screen writes to globals).
  void syncFromGlobals() {
    carMakeValue = globals.carMakeValue;
    carModelValue = globals.carModelValue;
    carTrimValue = globals.carTrimValue;
    modelYearValue = globals.modelYearValue;
    fuelValue = globals.fuelValue;
    transmissionValue = globals.transmissionValue;
    driveSystemValue = globals.driveSystemValue;
    littersValue = globals.littersValue;
    cylinderValue = globals.cylinderValue;
    engineAspiratedValue = globals.engineAspiratedValue;
    kilometresValue = globals.kilometresValue;
    carConditionValue = globals.carConditionValue;
    carMakeOriginValue = globals.carMakeOriginValue;
    regionalSpecsValue = globals.regionalSpecsValue;
    bodyTypeValue = globals.bodyTypeValue;
    specsTrimValue = globals.specsTrimValue;
    intColorValue = globals.IntColorValue;
    extColorValue = globals.ExtColorValue;
    steeringSideValue = globals.steeringSideValue;
    doorsValue = globals.doorsValue;
    seatsValue = globals.seatsValue;
    sunRoofValue = globals.sunRoofValue;
    conversationBodyValue = globals.ConversationBodyValue;
    motorWorldValue = globals.motorWorldValue;
    warrantyValue = globals.warrantyValue;
    sellingCountryValue = globals.sellingCountryValue;
    paymentMethodValue = globals.paymentMethodValue;
    locationValue = globals.locationValue;
    sellingPriceAsking = globals.sellingPriceAsking;
    sellingPriceValue = globals.sellingPriceValue;
    monthlyPriceAsking = globals.monthlyPriceAsking;
    monthlyPriceValue = globals.monthlyPriceValue;
    exportToValue = globals.exportToValue;
    exportPriceValue = globals.priceForExportValue;
    exportPriceAsking = globals.priceForExporAsking;
    primaryValues = globals.primaryValues;
    secondaryValues = globals.secondaryValue;
    loseTypeValue = globals.loseTypeValue;
    startValue = globals.startValue;
    saleValue = globals.saleValue;
    keysValue = globals.keysValue;
    isExport = globals.isexport;

    emit(buildState());
  }
}
