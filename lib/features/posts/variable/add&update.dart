import 'package:flutter/material.dart';

/// @deprecated This file contains legacy global mutable variables.
/// New code should use [BasePostFormCubit] from
///   lib/features/post_form/cubit/base_post_form_cubit.dart
/// These globals are kept temporarily as a bridge for external files
/// (filter_screen, category_car_screen, etc.) that still read from them.
/// The new cubits sync their field values to these globals automatically.

String? carMakeValue;
String? carTrimValue;
String? carModelValue;
String? modelYearValue;
String? bodyType;
String? postMotorWorld;
String? fuelValue;
String? transmissionValue;
String? driveSystemValue;
String? littersValue;
String? cylinderValue;
String? engineAspiratedValue;
String? businessGate;
String? carConditionValue;
String? kilometresValue;
String? kilomnumber;
String? carMakeOriginValue;
String? regionalSpecsValue;
String? specsTrimValue;
String? IntColorValue; //'Internal Color'
String? ExtColorValue; //'Internal Color', 'External Color',
String? steeringSideValue;
String? doorsValue;
String? seatsValue;
String? sunRoofValue;
String? ConversationBodyValue;
String? warrantyValue;
String? sellingCountryValue;
String? loseTypeValue;
String? startValue;
String? keysValue;
String? saleValue;
String? paymentMethodValue;
List<String> primaryValues = [];
String? bodyTypeValue;
String? motorWorldValue;
String? locationValue;
bool? isexport;

/// List
List<String> secondaryValue = [];

/// List
String? sellingPriceAsking;
String? monthlyPriceAsking;
String? sellingPriceValue;
String? monthlyPriceValue;
List<String>? exportToValue;
String? priceForExportValue;
String? priceForExporAsking;

/// Text Controller
// TextEditingController? motorWorldValueController = TextEditingController();
TextEditingController? kmOrMileController = TextEditingController();
// TextEditingController? bodyTypeValueController = TextEditingController();
TextEditingController? sellingPriceNumberController = TextEditingController();
TextEditingController? monthlyPriceNumberController = TextEditingController();
TextEditingController? exportPriceNumberController = TextEditingController();
TextEditingController? phoneController = TextEditingController();
TextEditingController? whatsAppController = TextEditingController();
TextEditingController? locationValueController = TextEditingController();
TextEditingController? zeroTypingValueController = TextEditingController();
TextEditingController typingNumberController = TextEditingController();

void resetAllGlobalVariables() {
  // Reset String variables
  carMakeValue = null;
  carTrimValue = null;
  carModelValue = null;
  modelYearValue = null;
  bodyType = null;
  postMotorWorld = null;
  fuelValue = null;
  transmissionValue = null;
  driveSystemValue = null;
  littersValue = null;
  cylinderValue = null;
  engineAspiratedValue = null;
  businessGate = null;
  carConditionValue = null;
  kilometresValue = null;
  carMakeOriginValue = null;
  regionalSpecsValue = null;
  specsTrimValue = null;
  IntColorValue = null;
  ExtColorValue = null;
  steeringSideValue = null;
  doorsValue = null;
  seatsValue = null;
  sunRoofValue = null;
  ConversationBodyValue = null;
  warrantyValue = null;
  sellingCountryValue = null;
  loseTypeValue = null;
  startValue = null;
  keysValue = null;
  saleValue = null;
  paymentMethodValue = null;

  // Reset Lists
  primaryValues.clear();
  secondaryValue.clear();
  exportToValue = null;

  // Price Fields
  sellingPriceAsking = null;
  monthlyPriceAsking = null;
  sellingPriceValue = null;
  monthlyPriceValue = null;
  priceForExportValue = null;
  priceForExporAsking = null;

  // Controllers
  kmOrMileController?.clear();
  sellingPriceNumberController?.clear();
  monthlyPriceNumberController?.clear();
  exportPriceNumberController?.clear();
  phoneController?.clear();
  whatsAppController?.clear();
  locationValueController?.clear();
  zeroTypingValueController?.clear();
  typingNumberController.clear();

  // Optional: إعادة تعيين القيم الافتراضية إذا لزم الأمر
  isexport = false;

  print("All global variables and controllers have been reset.");
}
