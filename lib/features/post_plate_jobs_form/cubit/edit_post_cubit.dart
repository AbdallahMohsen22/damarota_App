import 'dart:io';
import 'dart:typed_data';

import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/core/shared_constants.dart' as sc;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../../core/helpers/image_crop_helper.dart';
import '../../post/model/post_model.dart';
import '../../posts/variable/add&update.dart' as globals;
import '../data/post_form_constants.dart';
import 'base_post_form_cubit.dart';
import 'post_form_state.dart';

/// Cubit for **editing** an existing post.
/// Extends [BasePostFormCubit] and adds image management + edit API call.
class EditPostFormCubit extends BasePostFormCubit {
  EditPostFormCubit() : super();

  static EditPostFormCubit? get(context) => BlocProvider.of(context);

  final Dio _dio = Dio();

  // ─────────────── Images ───────────────
  List<File?> newImages = List.generate(25, (_) => null);
  List<String> oldImageUrls = [];

  @override
  List<String> getImagePaths() {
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
    return imageList;
  }

  // ─────────────── Initialize from existing Post ───────────────

  void initializeDataFromPost(Post? postModel) {
    emit(PostFormLoadingState());
    try {
      sellingPriceNumberController?.clear();
      monthlyPriceNumberController?.clear();
      kmOrMileController?.clear();
      locationValueController?.clear();

      if (postModel?.post == null) return;

      final postData = postModel!.post!;
      mainCategoryId = postData.mainCategoryId;
      subCategoryId = postData.subCategoryId;
      if (postData.images != null && postData.images!.isNotEmpty) {
        oldImageUrls = List<String>.from(postData.images!);
      }

      // Brand
      carMakeValue = postData.carMake;
      carModelValue = postData.carModel;
      carTrimValue = postData.carTrim;
      modelYearValue = (postData.modelYear ?? '').toString().split('.').first;

      // Technical
      fuelValue = postData.fuel ?? 'Petrol';
      transmissionValue = postData.transmission ?? 'AT';
      final rawSteering = (postData.steeringSide ?? '').toLowerCase();
      steeringSideValue =
          rawSteering.contains('hand') && !rawSteering.contains('hand ')
          ? rawSteering.replaceFirst('hand', 'hand ')
          : postData.steeringSide ?? 'Left-hand drive';

      // Formatting Litters: e.g. "2.0L" -> "2.0 L" (some API data has it combined)
      final rawLitters = postData.litters ?? '';
      littersValue = rawLitters.replaceAllMapped(
        RegExp(r'(\d)([L])', caseSensitive: false),
        (m) => '${m[1]} ${m[2]}',
      );
      if (littersValue!.isEmpty && sc.Constants.littersList.isNotEmpty) {
        littersValue = sc.Constants.littersList.first;
      }
      cylinderValue = postData.cylinder ?? 'V2';
      engineAspiratedValue = postData.engineAspirated ?? 'Electric';
      carConditionValue = postData.conditionMotor ?? 'Used';

      driveSystemValue = postData.driveSystem ?? 'FWD';

      // Mileage
      kilometresValue = postData.millageKm;
      final kilometresTypeValue = postData.millageMill != null
          ? postData.millageMill!.toString().replaceAll('.0', '')
          : '0';
      kmOrMileController?.text = kilometresTypeValue;

      // Specification
      bodyTypeValue = postData.bodyCategory ?? 'Micro';
      specsTrimValue = _normalizeFromList(
        postData.specsTrim,
        PostFormConstants.specsTrimList,
        'Full',
      );
      carMakeOriginValue = _normalizeFromList(
        postData.carmakeOrigin,
        PostFormConstants.carMakeOriginList,
        'Germany',
      );
      regionalSpecsValue = _normalizeFromList(
        postData.regionalSpecs,
        PostFormConstants.regionalSpecsList,
        'Middle East',
      );
      sunRoofValue = _normalizeFromList(
        postData.sunRoof,
        PostFormConstants.sunRoofList,
        'SunRoof',
      );
      intColorValue = _normalizeFromList(
        postData.intColor,
        PostFormConstants.intColorList,
        'Black',
      );
      extColorValue = _normalizeFromList(
        postData.extColor,
        PostFormConstants.extColorList,
        'Black',
      );
      doorsValue = _normalizeFromList(
        postData.doors,
        PostFormConstants.doorsList,
        '4',
      );
      seatsValue = _normalizeFromList(
        postData.seats,
        PostFormConstants.seatsList,
        '5',
      );
      conversationBodyValue = _normalizeFromList(
        postData.conversionBody,
        PostFormConstants.conversationBodyList,
        'Full Body',
      );
      locationValue = _normalizeFromList(
        postData.location,
        PostFormConstants.locationList,
        'Dubai',
      );
      motorWorldValue = _normalizeFromList(
        postData.motorWord,
        PostFormConstants.motorWorldList,
        'High performance Motors',
      );

      // Export
      isExport = postData.isExport;
      bool hasExportPrice =
          postData.priceForExport != null && postData.priceForExport! > 0;
      exportPriceAsking = (isExport == true && hasExportPrice)
          ? 'Typing...'
          : 'Asking';
      exportPriceValue = hasExportPrice
          ? postData.priceForExport?.toString().replaceAll('.0', '')
          : '';
      exportToValue = List<String>.from(postData.exportTo ?? []);
      // Filter to only known export countries to prevent DropDownMultiSelect crash
      exportToValue = exportToValue!
          .where((c) => PostFormConstants.exportCountryList.contains(c))
          .toList();
      exportPriceNumberController?.text = exportPriceValue ?? '';

      // Used / New specifics
      final usedAndNew = postData.usedAndNew;
      final damageObj = postData.damage;

      // Warranty fallback (web-like): usedAndNew -> postData -> damageObj
      final rawWarranty =
          usedAndNew?.warranty ?? postData.warranty ?? damageObj?.warranty;
      warrantyValue = _normalizeFromList(
        rawWarranty,
        PostFormConstants.warrantyList,
        null,
      );

      // Selling Country fallback (web-like): usedAndNew -> isExport check
      final hasExportData =
          postData.isExport == true &&
          (postData.exportTo != null && postData.exportTo!.isNotEmpty);
      final sellingCountryFromUsed = _normalizeFromList(
        usedAndNew?.sellingUAEOnly,
        PostFormConstants.sellingCountryList,
        '',
      );

      if (sellingCountryFromUsed.isNotEmpty) {
        sellingCountryValue = sellingCountryFromUsed;
      } else {
        sellingCountryValue = hasExportData ? 'UAE & Export Selling' : '';
      }

      if (usedAndNew != null) {
        paymentMethodValue = _normalizeFromList(
          usedAndNew.paymentMethod,
          PostFormConstants.paymentMethodList,
          null,
        );
        sellingPriceAsking = usedAndNew.sellingPriceasking;
        sellingPriceValue = usedAndNew.sellingPriceNumber
            ?.toString()
            .replaceAll('.0', '');
        monthlyPriceAsking = usedAndNew.monthlyPriceasking;
        monthlyPriceValue = usedAndNew.monthlyPriceNumder
            ?.toString()
            .replaceAll('.0', '');

        sellingPriceNumberController?.text = sellingPriceValue ?? '';
        monthlyPriceNumberController?.text = monthlyPriceValue ?? '';

        sellingPrice = double.tryParse(sellingPriceValue ?? '') ?? 0.0;
        monthlyPrice = double.tryParse(monthlyPriceValue ?? '') ?? 0.0;
      }

      // Damage / Auction Initialization with robust fallback and normalization
      final auctionObj = postData.auctionUsed;

      if (damageObj != null) {
        primaryValues = List<String>.from(damageObj.primaryDamage ?? []);
        secondaryValues = List<String>.from(damageObj.secondaryDamage ?? []);
      }

      // Loss Type fallback: damage -> post
      final rawLossType = damageObj?.lossType ?? postData.lossType;
      loseTypeValue = _normalizeFromList(
        rawLossType,
        PostFormConstants.lossTypeList,
        'Nill',
      );

      // Sale, Keys, Start fallbacks: auction -> damage -> post
      final rawSale = auctionObj?.sale ?? damageObj?.sale ?? postData.sale;
      saleValue = _normalizeFromList(
        rawSale,
        PostFormConstants.yesNoList,
        'No',
      );

      final rawKeys = auctionObj?.keys ?? damageObj?.keys ?? postData.keys;
      keysValue = _normalizeFromList(
        rawKeys,
        PostFormConstants.yesNoList,
        'Yes',
      );

      final rawStart = auctionObj?.start ?? damageObj?.start ?? postData.start;
      startValue = _normalizeFromList(
        rawStart,
        PostFormConstants.yesNoList,
        'Yes',
      );

      // Specific Damage/Auction Pricing
      if (damageObj != null &&
          (postData.conditionMotor == 'Damage' || postData.isDamage == true)) {
        sellingPriceAsking = damageObj.asking;
        if (sellingPriceAsking == 'Typing...') {
          sellingPriceValue = damageObj.typingNumder?.toString().replaceAll(
            '.0',
            '',
          );
        } else {
          sellingPriceValue = damageObj.currentBid;
        }
        sellingPriceNumberController?.text = sellingPriceValue ?? '';
        sellingPrice = double.tryParse(sellingPriceValue ?? '') ?? 0.0;
      }

      final safeRentType = List<String>.from(postData.rentType ?? []);

      // For rent posts: isRent can be bool true or string "true"
      final isRentPost =
          postData.isRent == true ||
          postData.isRent?.toString().toLowerCase() == 'true';

      // if (isRentPost) {
      //   if (safeRentType.isNotEmpty) {
      //     rentTypeValue = safeRentType.first;
      //   }

      //   // Initialize rent pricing from usedAndNew (server stores daily price there)
      //   // Always set for rent posts, overriding any previous values
      //   final rentMonthlyAsking = usedAndNew?.monthlyPriceasking;
      //   final rentMonthlyValue = usedAndNew?.monthlyPriceNumder
      //       ?.toString()
      //       .replaceAll('.0', '');

      //   if (rentMonthlyAsking != null && rentMonthlyAsking.isNotEmpty) {
      //     monthlyPriceAsking = rentMonthlyAsking;
      //     monthlyPriceValue = rentMonthlyValue;
      //     monthlyPriceNumberController?.text = monthlyPriceValue ?? '';
      //     monthlyPrice = double.tryParse(monthlyPriceValue ?? '') ?? 0.0;
      //   }

      //   // Initialize rent type price:
      //   // Server stores it in sellingPrice fields; fallback to monthly/daily price
      //   final rentSellingAsking = usedAndNew?.sellingPriceasking;
      //   final rentSellingValue = usedAndNew?.sellingPriceNumber
      //       ?.toString()
      //       .replaceAll('.0', '');

      //   if (rentSellingAsking != null && rentSellingAsking.isNotEmpty) {
      //     rentTypePriceAsking = rentSellingAsking;
      //     rentTypePriceValue = rentSellingValue;
      //   } else {
      //     // Fallback: copy daily price to rent type price
      //     rentTypePriceAsking = monthlyPriceAsking;
      //     rentTypePriceValue = monthlyPriceValue;
      //   }
      //   rentTypePriceNumberController?.text = rentTypePriceValue ?? '';
      // }

      if (isRentPost) {
        if (safeRentType.isNotEmpty) {
          rentTypeValue = safeRentType.first;
        }

        // Daily price is stored server-side in SellingPriceNumber/SellingPriceasking
        final rentDailyAsking = usedAndNew?.sellingPriceasking;
        final rentDailyValue = usedAndNew?.sellingPriceNumber
            ?.toString()
            .replaceAll('.0', '');

        if (rentDailyAsking != null && rentDailyAsking.isNotEmpty) {
          monthlyPriceAsking = rentDailyAsking;
          monthlyPriceValue = rentDailyValue;
          monthlyPriceNumberController?.text = monthlyPriceValue ?? '';
          monthlyPrice = double.tryParse(monthlyPriceValue ?? '') ?? 0.0;
        }

        // Weekly/Monthly/Yearly rent-type price is stored server-side in MonthlyPriceNumder/MonthlyPriceasking
        final rentTypeAsking = usedAndNew?.monthlyPriceasking;
        final rentTypeValueStr = usedAndNew?.monthlyPriceNumder
            ?.toString()
            .replaceAll('.0', '');

        if (rentTypeAsking != null && rentTypeAsking.isNotEmpty) {
          rentTypePriceAsking = rentTypeAsking;
          rentTypePriceValue = rentTypeValueStr;
        } else {
          // Fallback: copy daily price to rent type price
          rentTypePriceAsking = monthlyPriceAsking;
          rentTypePriceValue = monthlyPriceValue;
        }
        rentTypePriceNumberController?.text = rentTypePriceValue ?? '';
      }

      // Location

      locationValueController?.text = locationValue ?? '';

      globals.exportToValue = exportToValue;
      globals.priceForExportValue = postData.priceForExport
          ?.toString()
          .replaceAll('.0', '');
      globals.priceForExporAsking = postData.isExport != true
          ? 'Typing...'
          : 'Asking';

      // Contact
      phoneController?.text = postData.mobile ?? '';
      whatsAppController?.text = postData.whatsapp ?? '';

      // Sync to legacy globals so existing widgets can read them
      _syncToGlobalsForEdit();

      emit(PostFormDataLoaded());
    } catch (e, stack) {
      debugPrint('❌ EditPost initializeDataFromPost error: $e');
      debugPrint('$stack');
      emit(PostFormErrorState(errorMessage: 'Failed to load edit data'));
    }
  }

  void _syncToGlobalsForEdit() {
    // Manually push key values that widgets read from globals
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
    globals.carConditionValue = carConditionValue;
    globals.bodyTypeValue = bodyTypeValue;
    globals.bodyType = bodyTypeValue;
    globals.specsTrimValue = specsTrimValue;
    globals.carMakeOriginValue = carMakeOriginValue;
    globals.regionalSpecsValue = regionalSpecsValue;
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
    globals.kilometresValue = kilometresValue;
    globals.isexport = isExport;
    globals.exportToValue = exportToValue;
    globals.priceForExportValue = exportPriceValue;
    globals.priceForExporAsking = exportPriceAsking;

    // Damage / Auction
    globals.primaryValues = primaryValues;
    globals.secondaryValue = secondaryValues;
    globals.loseTypeValue = loseTypeValue;
    globals.saleValue = saleValue;
    globals.keysValue = keysValue;
    globals.startValue = startValue;

    // Sync controllers
    globals.kmOrMileController = kmOrMileController;
    globals.sellingPriceNumberController = sellingPriceNumberController;
    globals.monthlyPriceNumberController = monthlyPriceNumberController;
    globals.exportPriceNumberController = exportPriceNumberController;
    globals.phoneController = phoneController;
    globals.whatsAppController = whatsAppController;
    globals.locationValueController = locationValueController;
  }

  // ─────────────── Helpers to normalize API strings to dropdown options ───────────────

  String _normalizeFromList(
    String? raw,
    List<String> options,
    String? fallback,
  ) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) {
      return fallback ?? (options.isNotEmpty ? options.first : '');
    }

    final lowerRaw = trimmed.toLowerCase();
    final compactRaw = lowerRaw.replaceAll(' ', '');

    for (final opt in options) {
      final optLower = opt.trim().toLowerCase();
      // Try exact match first
      if (optLower == lowerRaw) {
        return opt;
      }
      // Try compact match (ignore spaces)
      if (optLower.replaceAll(' ', '') == compactRaw) {
        return opt;
      }
    }
    return fallback ?? (options.isNotEmpty ? options.first : trimmed);
  }

  // ─────────────── Image Picking ───────────────

  // Future<void> pickImage(int index, ImagePicker picker,
  //     {ImageSource source = ImageSource.gallery}) async {
  //   final image = await picker.pickImage(source: source);
  //   if (image != null && index >= 0 && index < newImages.length) {
  //     final file = File(image.path);
  //     if (!file.existsSync()) return;

  //     if (index < oldImageUrls.length) {
  //       oldImageUrls.removeAt(index);
  //     }

  //     newImages[index] = file;
  //     emit(PostFormImagesUpdated(
  //       newImages: [...newImages],
  //       oldImageUrls: [...oldImageUrls],
  //     ));
  //   }
  // }

  Future<void> pickImage(
    int index,
    ImagePicker picker, {
    ImageSource source = ImageSource.gallery,
  }) async {
    final image = await picker.pickImage(source: source);
    if (image == null || index < 0 || index >= newImages.length) return;

    final rawFile = File(image.path);
    if (!rawFile.existsSync()) return;

    if (index < oldImageUrls.length) {
      oldImageUrls.removeAt(index);
    }

    newImages[index] = rawFile;
    emit(
      PostFormImagesUpdated(
        newImages: [...newImages],
        oldImageUrls: [...oldImageUrls],
      ),
    );
  }

  void removeImage(int index) {
    if (index >= 0 && index < newImages.length) {
      newImages[index] = null;
      if (index < oldImageUrls.length) {
        oldImageUrls.removeAt(index);
      }
      emit(
        PostFormImagesUpdated(
          newImages: [...newImages],
          oldImageUrls: [...oldImageUrls],
        ),
      );
    }
  }

  // ─────────────── Edit Post API ───────────────

  Future<void> editPost(int id) async {
    emit(PostFormLoadingState());

    final isDamage =
        carConditionValue == 'Damaged' || carConditionValue == 'Damage';
    final primaryDamage = isDamage ? primaryValues : null;
    final secondaryDamage = isDamage ? secondaryValues : null;

    // Mileage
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
    } else {
      String cleanedText = kmOrMileController!.text.trim();
      if (cleanedText.toLowerCase() == 'zero') {
        millageMill = '0';
      } else {
        cleanedText = cleanedText.replaceAll(RegExp(r'[^0-9.]'), '');
        if (cleanedText.isEmpty || double.tryParse(cleanedText) == null) {
          emit(
            PostFormErrorState(
              errorMessage: 'Please enter a valid number for mileage.',
            ),
          );
          return;
        }
        millageMill = cleanedText;
      }
    }

    // Prepare images
    List<MultipartFile> imageFilesList = [];
    final maxIndex = newImages.length > oldImageUrls.length
        ? newImages.length
        : oldImageUrls.length;

    for (int i = 0; i < maxIndex; i++) {
      if (i < newImages.length && newImages[i] != null) {
        final file = newImages[i]!;
        if (file.existsSync()) {
          imageFilesList.add(await MultipartFile.fromFile(file.path));
        }
      } else if (i < oldImageUrls.length && oldImageUrls[i].isNotEmpty) {
        try {
          final file = await _downloadImageFromUrl(oldImageUrls[i]);
          if (file != null && file.existsSync()) {
            final ext = file.path.contains('.')
                ? file.path.substring(file.path.lastIndexOf('.'))
                : '.jpg';
            final shortName = 'img_${const Uuid().v4().substring(0, 8)}$ext';
            imageFilesList.add(
              await MultipartFile.fromFile(file.path, filename: shortName),
            );
          }
        } catch (e) {
          debugPrint('Error downloading old image at index $i: $e');
        }
      }
    }

    final bool safeIsExport = isExport ?? false;

    final bool isRental = (sc.profileBusinessCity ?? '').toLowerCase().contains(
      'rent',
    );

    final rawMap = <String, dynamic>{
      'Images': imageFilesList,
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
      'BodyCategory': bodyTypeValue,
      'SpecsTrim': specsTrimValue,
      'ExtColor': extColorValue,
      'IntColor': intColorValue,
      'SteeringSide': steeringSideValue,
      'Doors': doorsValue,
      'Seats': seatsValue,
      'SunRoof': sunRoofValue,
      'ConversionBody': conversationBodyValue,
      'MotorWord': motorWorldValue,
      'Warranty': warrantyValue,
      'SellingUAEOnly': sellingCountryValue,
      'PaymentMethod': paymentMethodValue,
      // 'SellingPriceNumber': isRental
      //     ? ((rentTypePriceAsking == 'Typing...' ||
      //             rentTypePriceAsking == 'Add price')
      //         ? (double.tryParse(rentTypePriceNumberController?.text ?? '0') ??
      //             0.0)
      //         : 0)
      //     : sellingPrice,
      // 'SellingPriceasking': isRental
      //     ? (rentTypePriceAsking ?? sellingPriceAsking)
      //     : sellingPriceAsking,
      // 'MonthlyPriceNumder': monthlyPrice,
      // 'MonthlyPriceasking': monthlyPriceAsking,
      'SellingPriceNumber': isRental
          ? ((monthlyPriceAsking == 'Typing...' ||
                    monthlyPriceAsking == 'Add price')
                ? (monthlyPrice ?? 0.0)
                : 0)
          : sellingPrice,
      'SellingPriceasking': isRental
          ? (monthlyPriceAsking ?? 'Asking')
          : sellingPriceAsking,
      'MonthlyPriceNumder': isRental
          ? ((rentTypePriceAsking == 'Typing...' ||
                    rentTypePriceAsking == 'Add price')
                ? (double.tryParse(
                        rentTypePriceNumberController?.text ?? '0',
                      ) ??
                      0.0)
                : 0)
          : monthlyPrice,
      'MonthlyPriceasking': isRental
          ? (rentTypePriceAsking ?? 'Asking')
          : monthlyPriceAsking,
      'Mobile': (() {
        String base = phoneController?.text.trim() ?? '';
        if (base.startsWith('+971')) return base;
        if (base.startsWith('971')) return '+$base';
        return '+971$base';
      })(),
      'Whatsapp': (() {
        String base = whatsAppController?.text.trim() ?? '';
        if (base.startsWith('+971')) return base;
        if (base.startsWith('971')) return '+$base';
        return '+971$base';
      })(),
      'Location': locationValue,
      'BusinessGate': sc.profileBusinessGate ?? 'Sell',
      'ConditionMotor': isRental ? 'New' : carConditionValue,
      'IsDamage': isDamage,
      'PrimaryDamage': primaryDamage,
      'SecondaryDamage': secondaryDamage,
      'LossType': loseTypeValue,
      'Sale': saleValue,
      'Keys': keysValue,
      'Start': startValue,
      'CurrentBid': (double.tryParse(sellingPriceValue ?? '0') ?? 0.0)
          .toString(),
      'Asking': sellingPriceAsking,
      'TypingNumder':
          (sellingPriceAsking == 'Typing...' ||
              sellingPriceAsking == 'Add price')
          ? (double.tryParse(typingNumberController.text) ?? 0)
          : null,
      'IsExport': safeIsExport,
      'ExportTo': exportToValue,
      'PriceForExport': exportPriceAsking == 'Typing...' ? exportPrice : 0.0,
      'IsRent': isRental,
      'RentType': rentTypeValue,
      'RentTime': null,
    };

    // Remove null values and sanitize lists — Dio FormData crashes on null entries
    rawMap.removeWhere((key, value) => value == null);
    // Also filter null elements inside lists (e.g. exportToValue from JSON .cast<String>())
    for (final key in rawMap.keys.toList()) {
      final value = rawMap[key];
      if (value is List) {
        rawMap[key] = value.where((e) => e != null).toList();
      }
    }

    final formData = FormData.fromMap(rawMap);

    try {
      final headers = <String, dynamic>{
        ApiConstants.tokenTitle: ApiConstants.tokenBody,
        'Accept': 'application/json',
        'User-Agent': 'DamarotaApp/1.0.0 (Flutter)',
        'Origin': ApiConstants.isLocal
            ? 'http://192.168.70.166:5081'
            : 'https://damarota012-001-site1.rtempurl.com',
        'Referer': '${ApiConstants.imageApi}',
      };

      final response = await _dio.put(
        '${ApiConstants.apiBaseUrl}${ApiConstants.editPost}',
        queryParameters: {'id': id, 'userId': sc.uId},
        data: formData,
        options: Options(
          headers: headers,
          followRedirects: true,
          validateStatus: (status) => status! < 500,
        ),
      );

      if (response.statusCode == 200) {
        sc.logger.i('Edit Post Success');
        emit(PostFormSuccessState());
      } else if (response.statusCode == 403) {
        final errorMsg =
            response.data?.toString() ?? 'Request blocked by ModSecurity.';
        emit(PostFormErrorState(errorMessage: errorMsg));
      } else {
        emit(PostFormErrorState(errorMessage: 'Error: ${response.statusCode}'));
      }
    } on DioException catch (e) {
      String errorMessage = 'Unknown error occurred';
      final res = e.response;
      if (res != null) {
        if (res.data is Map) {
          errorMessage =
              res.data['message']?.toString() ??
              res.data['error']?.toString() ??
              res.data.toString();
        } else if (res.data != null) {
          errorMessage = res.data.toString();
        } else {
          errorMessage = res.statusMessage ?? 'HTTP ${res.statusCode}';
        }
      } else {
        errorMessage = e.message ?? e.toString();
      }
      emit(PostFormErrorState(errorMessage: errorMessage));
    } catch (e) {
      emit(PostFormErrorState(errorMessage: e.toString()));
    }
  }

  // ─────────────── Helpers ───────────────

  Future<File?> _downloadImageFromUrl(String imageUrl) async {
    try {
      String fullUrl = imageUrl;
      if (!imageUrl.startsWith('http://') && !imageUrl.startsWith('https://')) {
        fullUrl = '${ApiConstants.imageApi}$imageUrl';
      }

      final response = await _dio.get(
        fullUrl,
        options: Options(
          responseType: ResponseType.bytes,
          headers: {ApiConstants.tokenTitle: ApiConstants.tokenBody},
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        final tempDir = Directory.systemTemp;
        final fileName = imageUrl
            .split('/')
            .last
            .replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final file = File('${tempDir.path}/edit_post_${timestamp}_$fileName');
        await file.writeAsBytes(response.data as Uint8List);
        return file;
      }
      return null;
    } catch (e) {
      debugPrint('Error downloading image from $imageUrl: $e');
      return null;
    }
  }

  // ─────────────── Reset ───────────────

  @override
  void resetLocalVariables() {
    super.resetLocalVariables();
    newImages = List.generate(25, (_) => null);
    oldImageUrls.clear();
  }
}
