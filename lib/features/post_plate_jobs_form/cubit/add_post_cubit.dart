import 'dart:io';

import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/cache_helper.dart';
import '../../../core/helpers/push_notifications.dart';
import '../data/post_type_config.dart';
import 'base_post_form_cubit.dart';
import 'post_form_state.dart';

/// Cubit for **adding** a new post.
/// Extends [BasePostFormCubit] and only adds upload-specific logic.
class AddPostFormCubit extends BasePostFormCubit {
  AddPostFormCubit() : super() {
    // Set carCondition from config (web: cfg.conditionMotor), e.g. 'New' for sellNew
    final config = PostTypeConfig.getPostTypeConfig(derivedPostType);
    final conditionMotor = config['conditionMotor'];
    if (conditionMotor is String && conditionMotor.isNotEmpty) {
      carConditionValue = conditionMotor;
    }
    emit(buildState());
  }

  static AddPostFormCubit? get(context) => BlocProvider.of(context);

  // ─────────────── Images (local files only) ───────────────
  List<File?> imageFiles = List.filled(25, null);

  @override
  List<String> getImagePaths() {
    return imageFiles
        .map((f) => f?.path ?? '')
        .where((path) => path.isNotEmpty)
        .toList();
  }

  bool validateImages() {
    final count = imageFiles.where((file) => file != null).length;
    return count >= 2;
  }

  // ─────────────── State Builder ───────────────

  @override
  PostFormState buildState() {
    return AddPostFormState(
      postType: derivedPostType,
      carMake: carMakeValue,
      carModel: carModelValue,
      carTrim: carTrimValue,
      modelYear: modelYearValue,
      fuelType: fuelValue,
      transmission: transmissionValue,
      driveSystem: driveSystemValue,
      litters: littersValue,
      cylinders: cylinderValue,
      engineAspirated: engineAspiratedValue,
      kilometresType: kilometresValue,
      kilometres: kmOrMileController?.text,
      zeroTyping: null, // derived inside widget if needed
      carCondition: carConditionValue,
      carMakeOrigin: carMakeOriginValue,
      regionalSpecs: regionalSpecsValue,
      bodyType: bodyTypeValue,
      specsTrim: specsTrimValue,
      intColor: intColorValue,
      extColor: extColorValue,
      steeringSide: steeringSideValue,
      doors: doorsValue,
      seats: seatsValue,
      sunRoof: sunRoofValue,
      conversationBody: conversationBodyValue,
      motorWorld: motorWorldValue,
      sellingPriceAsking: sellingPriceAsking,
      sellingPriceValue: sellingPriceValue,
      sellingPrice: sellingPrice,
      monthlyPriceAsking: monthlyPriceAsking,
      monthlyPriceValue: monthlyPriceValue,
      monthlyPrice: monthlyPrice,
      depositAsking: null,
      depositValue: null,
      deposit: null,
      rentType: rentTypeValue,
      exportPriceAsking: exportPriceAsking,
      exportPriceValue: exportPriceValue,
      exportPrice: exportPrice,
      warranty: warrantyValue,
      insurance: null,
      maintenance: null,
      location: locationValue,
      sellingCountry: sellingCountryValue,
      paymentMethod: paymentMethodValue,
      taxVat: null,
      phone: phoneController?.text ?? '',
      whatsApp: whatsAppController?.text ?? '',
      imageFiles: imageFiles,
      oldImages: const [],
    );
  }

  String get derivedPostType {
    if (profileBusinessGate == null) return 'sellNew';

    final isRental = (profileBusinessCity ?? '').toLowerCase().contains('rent');
    final gate = (profileBusinessGate ?? '').trim().toLowerCase();

    // Use the CURRENT car condition selected in the form if available,
    // otherwise fall back to the profile's motorGate config.
    final String currentCondition = (carConditionValue ?? '')
        .trim()
        .toLowerCase();

    String cond;
    if (currentCondition.isNotEmpty) {
      // User has selected a condition in the form — use it
      cond = currentCondition;
    } else {
      // Fall back to profile motorGate
      final String motorGateStr = GlobalCacheHelper.getData('motorGate') ?? '';
      final List<String> gates = motorGateStr
          .split(',')
          .map((e) => e.trim().toLowerCase())
          .toList();

      final condForAuction = gates.contains('used')
          ? 'used'
          : gates.contains('damage')
          ? 'damage'
          : (gate == 'auction' ? 'damage' : 'new');

      final condForSell = gates.contains('damage')
          ? 'damage'
          : gates.contains('used')
          ? 'used'
          : gates.contains('new')
          ? 'new'
          : 'new';

      cond = gate == 'auction' ? condForAuction : condForSell;
    }

    if (isRental) return 'rent';
    if (gate == 'auction')
      return cond == 'used' ? 'auctionUsed' : 'auctionDamage';

    final isSellGate = [
      'sell',
      'motor',
      'trade',
      'showroom',
      'dubai',
    ].contains(gate);

    if (isSellGate) {
      if (cond == 'damage') return 'sellDamage';
      if (cond == 'used') return 'sellUsed';
      return 'sellNew';
    }

    return 'sellNew';
  }

  // ─────────────── Upload Post ───────────────

  final Dio _dio = Dio();

  Future<void> uploadPost({
    required int catId,
    required int mainCatId,
    required BuildContext context,
  }) async {
    emit(PostFormLoadingState());

    carConditionValue ??= 'New';
    mainCategoryId = mainCatId;
    subCategoryId = catId;

    // Mileage handling
    String millageMill;
    if (carConditionValue == 'New') {
      millageMill = '0';
    } else if (kmOrMileController!.text.isEmpty) {
      emit(
        PostFormErrorState(
          errorMessage: 'Please enter a valid number for mileage.',
        ),
      );
      return;
    } else if (kmOrMileController!.text == 'Zero') {
      millageMill = '0';
    } else {
      millageMill = kmOrMileController!.text;
    }

    final isExportFlag =
        exportToValue != null &&
        exportToValue!.isNotEmpty &&
        exportPriceValue != null;
    final isDamage = carConditionValue == 'Damage';
    final isRental = (profileBusinessCity ?? '').toLowerCase().contains('rent');

    // Prepare image multiparts
    List<MultipartFile> imageMultiParts = [];
    for (var file in imageFiles) {
      if (file != null && file.existsSync()) {
        try {
          imageMultiParts.add(await MultipartFile.fromFile(file.path));
        } catch (e) {
          debugPrint('Error creating multipart file for ${file.path}: $e');
        }
      }
    }

    // Match website postFormData.js exactly
    final config = PostTypeConfig.getPostTypeConfig(derivedPostType);
    final businessGate =
        config['businessGate'] ?? profileBusinessGate ?? 'Sell';

    // final monthlyIsAddPrice =
    //     monthlyPriceAsking == 'Typing...' || monthlyPriceAsking == 'Add price';
    // final sellingIsTyping =
    //     sellingPriceAsking == 'Typing...' || sellingPriceAsking == 'Add price';
    final monthlyIsAddPrice =
        monthlyPriceAsking == 'Typing...' || monthlyPriceAsking == 'Add price';
    final sellingIsTyping =
        sellingPriceAsking == 'Typing...' || sellingPriceAsking == 'Add price';

    // ── Rent-specific price remap ──
    // UI "Daily Price" field writes into monthlyPriceAsking/monthlyPrice.
    // UI "Price (Weekly/Monthly/Yearly)" field writes into rentTypePriceAsking/rentTypePriceValue.
    // Server expects: SellingPriceNumber/asking = daily price, MonthlyPriceNumder/asking = rent-type price.
    final String rentSellingPriceAsking = monthlyPriceAsking ?? 'Asking';
    final double rentSellingPriceNumber = monthlyIsAddPrice
        ? (monthlyPrice ?? 0)
        : 0;

    final bool rentTypeIsAddPrice =
        rentTypePriceAsking == 'Typing...' ||
        rentTypePriceAsking == 'Add price';
    final double rentTypePriceNum =
        double.tryParse(rentTypePriceValue ?? '') ?? 0.0;
    final String rentMonthlyPriceAsking = rentTypePriceAsking ?? 'Asking';
    final double rentMonthlyPriceNumber = rentTypeIsAddPrice
        ? rentTypePriceNum
        : 0;

    final formData = FormData.fromMap({
      'Images': imageMultiParts,
      'CarMake': carMakeValue ?? '',
      'CarModel': carModelValue ?? '',
      'CarTrim': carTrimValue ?? '',
      'ModelYear': modelYearValue ?? '',
      'Fuel': fuelValue ?? 'Petrol',
      'Transmission': transmissionValue ?? 'AT',
      'DriveSystem': driveSystemValue ?? 'FWD',
      'Litters': littersValue ?? '',
      'Cylinder': cylinderValue ?? 'V2',
      'EngineAspirated': engineAspiratedValue ?? 'Electric',
      'MillageKm': kilometresValue ?? 'Kms',
      'MillageMill': millageMill,
      'CarmakeOrigin': carMakeOriginValue ?? 'Rent',
      'RegionalSpecs': regionalSpecsValue ?? 'Rent',
      'BodyCategory': bodyTypeValue ?? '',
      'SpecsTrim': specsTrimValue ?? 'Rent',
      'ExtColor': extColorValue ?? '',
      'IntColor': intColorValue ?? '',
      'SteeringSide': steeringSideValue ?? 'Rent',
      'Doors': doorsValue ?? '',
      'Seats': seatsValue ?? '',
      'SunRoof': sunRoofValue ?? '',
      'ConversionBody': conversationBodyValue ?? '',
      'MotorWord': motorWorldValue ?? '',
      'Warranty': warrantyValue ?? 'Rent',
      'SellingUAEOnly': sellingCountryValue ?? 'Rent',
      'PaymentMethod': paymentMethodValue ?? 'Rent',

      // 'SellingPriceNumber': sellingIsTyping ? (sellingPrice ?? 0) : 0,
      // 'SellingPriceasking': sellingPriceAsking ?? 'Asking',
      // 'MonthlyPriceNumder': monthlyIsAddPrice ? (monthlyPrice ?? 0) : 0,
      // 'MonthlyPriceasking': monthlyPriceAsking == 'Ask us'
      //     ? 'Ask us'
      //     : (monthlyIsAddPrice
      //           ? 'Typing...'
      //           : (monthlyPriceAsking ?? 'Asking')),
      'SellingPriceNumber': isRental
          ? rentSellingPriceNumber
          : (sellingIsTyping ? (sellingPrice ?? 0) : 0),
      'SellingPriceasking': isRental
          ? rentSellingPriceAsking
          : (sellingPriceAsking ?? 'Asking'),
      'MonthlyPriceNumder': isRental
          ? rentMonthlyPriceNumber
          : (monthlyIsAddPrice ? (monthlyPrice ?? 0) : 0),
      'MonthlyPriceasking': isRental
          ? rentMonthlyPriceAsking
          : (monthlyPriceAsking == 'Ask us'
                ? 'Ask us'
                : (monthlyIsAddPrice
                      ? 'Typing...'
                      : (monthlyPriceAsking ?? 'Asking'))),
      'Mobile': (() {
        String base = phoneController?.text.trim() ?? '';
        if (base.isEmpty) return GlobalCacheHelper.getData('phone');
        if (base.startsWith('+971')) return base;
        if (base.startsWith('971')) return '+$base';
        return '+971$base';
      })(),
      'Whatsapp': (() {
        String base = whatsAppController?.text.trim() ?? '';
        if (base.isEmpty) return GlobalCacheHelper.getData('whatsApp');
        if (base.startsWith('+971')) return base;
        if (base.startsWith('971')) return '+$base';
        return '+971$base';
      })(),
      'Location': locationValue ?? '',
      'BusinessGate': businessGate,
      'ConditionMotor': isRental ? 'New' : (carConditionValue ?? 'New'),
      'IsDamage': isDamage ? 'true' : 'false',
      if (isDamage) 'PrimaryDamage': primaryValues,
      if (isDamage) 'SecondaryDamage': secondaryValues,
      'LossType': loseTypeValue ?? '',
      'Sale': saleValue ?? '',
      'Keys': keysValue ?? '',
      'Start': startValue ?? '',
      'CurrentBid': sellingIsTyping ? (sellingPrice ?? 0) : 0,
      'Asking': sellingPriceAsking ?? '',
      'TypingNumder': sellingIsTyping ? (sellingPrice ?? 0) : 0,
      'IsExport': isExportFlag ? 'true' : 'false',
      if (exportToValue != null) 'ExportTo': exportToValue,
      'PriceForExport': exportPriceAsking == 'Typing...'
          ? (exportPrice ?? 0)
          : 0,
      'IsRent': isRental ? 'true' : 'false',
      if (rentTypeValue != null) 'RentType': rentTypeValue,
    });

    debugPrint('═══════════════════ UPLOAD DEBUG ═══════════════════');
    debugPrint('derivedPostType=$derivedPostType');
    debugPrint('profileBusinessCity=$profileBusinessCity');
    debugPrint('profileBusinessGate=$profileBusinessGate');
    debugPrint('resolvedBusinessGate=$businessGate');
    debugPrint('isRental=$isRental');
    for (final field in formData.fields) {
      debugPrint('  ${field.key}: ${field.value}');
    }
    debugPrint('═══════════════════════════════════════════════════');

    await _dio
        .post(
          '${ApiConstants.apiBaseUrl}${ApiConstants.addPost}',
          queryParameters: {'Userid': uId, 'catId': catId},
          data: formData,
        )
        .then((v) async {
          debugPrint('📥 Server response: ${v.statusCode} - ${v.data}');
          if (v.statusCode == 200 || v.statusCode == 500) {
            await sendNotify(
              'New Post Added',
              '${CacheHelper.getData(key: "userName")} added a new post',
            );
            logger.i('Add Post Success');
            emit(PostFormSuccessState());
          } else {
            logger.w(v.statusCode.toString());
            emit(PostFormErrorState(errorMessage: v.statusCode.toString()));
          }
        })
        .catchError((e, stackTrace) {
          if (e is DioException) {
            if (e.response?.statusCode == 400) {
              final msg = e.response!.data?.toString() ?? 'Bad Request';
              emit(PostFormErrorState(errorMessage: msg));
            } else if (e.response?.statusCode == 500) {
              sendNotify(
                'New Post Added',
                '${CacheHelper.getData(key: "userName")} added a new post',
              ).then((_) => emit(PostFormSuccessState()));
            } else {
              String errorMessage = 'Server error';
              try {
                if (e.response?.data is Map<String, dynamic>) {
                  errorMessage =
                      e.response!.data['message'] ??
                      e.response!.data['error'] ??
                      e.response!.statusMessage ??
                      'Server error';
                } else if (e.response?.data is String) {
                  errorMessage = e.response!.data as String;
                } else {
                  errorMessage = e.response?.statusMessage ?? 'Server error';
                }
              } catch (_) {
                errorMessage = e.response?.statusMessage ?? 'Server error';
              }
              emit(PostFormErrorState(errorMessage: errorMessage));
            }
          } else {
            emit(PostFormErrorState(errorMessage: e.toString()));
          }
        });
  }

  // ─────────────── Reset ───────────────

  @override
  void resetLocalVariables() {
    super.resetLocalVariables();
    imageFiles = List.filled(25, null);
  }
}
