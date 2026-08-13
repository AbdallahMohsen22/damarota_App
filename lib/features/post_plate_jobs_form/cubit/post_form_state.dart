import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:damarota_new/features/post/model/plate_model.dart';

/// Unified state classes for both Add Post and Edit Post cubits.
abstract class PostFormState extends Equatable {
  @override
  List<Object?> get props => [];
}

// ─────────────────── Common States ───────────────────

class PostFormInitialState extends PostFormState {}

class PostFormLoadingState extends PostFormState {}

class PostFormSuccessState extends PostFormState {}

class PostFormErrorState extends PostFormState {
  final String errorMessage;
  PostFormErrorState({required this.errorMessage});

  @override
  List<Object?> get props => [errorMessage];
}

// ─────────────────── Data States ───────────────────

/// Emitted after data has been loaded/initialized (e.g. edit mode).
class PostFormDataLoaded extends PostFormState {}

/// Emitted when a field value changes (legacy).
class PostFormFieldUpdated extends PostFormState {
  final int timestamp;
  PostFormFieldUpdated() : timestamp = DateTime.now().millisecondsSinceEpoch;

  @override
  List<Object?> get props => [timestamp];
}

/// The comprehensive state used for the Add Post form, mirroring the web form state.
class AddPostFormState extends PostFormState {
  final int timestamp;
  final String postType;

  // Form Fields
  final String? carMake;
  final String? carModel;
  final String? carTrim;
  final String? modelYear;

  final String? fuelType;
  final String? transmission;
  final String? driveSystem;
  final String? litters;
  final String? cylinders;
  final String? engineAspirated;
  final String? kilometresType;
  final String? kilometres;
  final String? zeroTyping;
  final String? carCondition;

  final String? carMakeOrigin;
  final String? regionalSpecs;
  final String? bodyType;
  final String? specsTrim;
  final String? intColor;
  final String? extColor;
  final String? steeringSide;
  final String? doors;
  final String? seats;
  final String? sunRoof;
  final String? conversationBody;
  final String? motorWorld;

  final String? sellingPriceAsking;
  final String? sellingPriceValue;
  final double? sellingPrice;

  final String? monthlyPriceAsking;
  final String? monthlyPriceValue;
  final double? monthlyPrice;

  final String? depositAsking;
  final String? depositValue;
  final double? deposit;

  final String? rentType;
  final String? exportPriceAsking;
  final String? exportPriceValue;
  final double? exportPrice;

  final String? warranty;
  final String? insurance;
  final String? maintenance;
  final String? location;
  final String? sellingCountry;
  final String? paymentMethod;
  final String? taxVat;

  final String? phone;
  final String? whatsApp;

  final List<File?> imageFiles;
  final List<String> oldImages;

  AddPostFormState({
    this.postType = '',
    this.carMake,
    this.carModel,
    this.carTrim,
    this.modelYear,
    this.fuelType,
    this.transmission,
    this.driveSystem,
    this.litters,
    this.cylinders,
    this.engineAspirated,
    this.kilometresType,
    this.kilometres,
    this.zeroTyping,
    this.carCondition,
    this.carMakeOrigin,
    this.regionalSpecs,
    this.bodyType,
    this.specsTrim,
    this.intColor,
    this.extColor,
    this.steeringSide,
    this.doors,
    this.seats,
    this.sunRoof,
    this.conversationBody,
    this.motorWorld,
    this.sellingPriceAsking,
    this.sellingPriceValue,
    this.sellingPrice,
    this.monthlyPriceAsking,
    this.monthlyPriceValue,
    this.monthlyPrice,
    this.depositAsking,
    this.depositValue,
    this.deposit,
    this.rentType,
    this.exportPriceAsking,
    this.exportPriceValue,
    this.exportPrice,
    this.warranty,
    this.insurance,
    this.maintenance,
    this.location,
    this.sellingCountry,
    this.paymentMethod,
    this.taxVat,
    this.phone,
    this.whatsApp,
    this.imageFiles = const [],
    this.oldImages = const [],
  }) : timestamp = DateTime.now().millisecondsSinceEpoch;

  AddPostFormState copyWith({
    String? postType,
    String? carMake,
    String? carModel,
    String? carTrim,
    String? modelYear,
    String? fuelType,
    String? transmission,
    String? driveSystem,
    String? litters,
    String? cylinders,
    String? engineAspirated,
    String? kilometresType,
    String? kilometres,
    String? zeroTyping,
    String? carCondition,
    String? carMakeOrigin,
    String? regionalSpecs,
    String? bodyType,
    String? specsTrim,
    String? intColor,
    String? extColor,
    String? steeringSide,
    String? doors,
    String? seats,
    String? sunRoof,
    String? conversationBody,
    String? motorWorld,
    String? sellingPriceAsking,
    String? sellingPriceValue,
    double? sellingPrice,
    String? monthlyPriceAsking,
    String? monthlyPriceValue,
    double? monthlyPrice,
    String? depositAsking,
    String? depositValue,
    double? deposit,
    String? rentType,
    String? exportPriceAsking,
    String? exportPriceValue,
    double? exportPrice,
    String? warranty,
    String? insurance,
    String? maintenance,
    String? location,
    String? sellingCountry,
    String? paymentMethod,
    String? taxVat,
    String? phone,
    String? whatsApp,
    List<File?>? imageFiles,
    List<String>? oldImages,
  }) {
    return AddPostFormState(
      postType: postType ?? this.postType,
      carMake: carMake ?? this.carMake,
      carModel: carModel ?? this.carModel,
      carTrim: carTrim ?? this.carTrim,
      modelYear: modelYear ?? this.modelYear,
      fuelType: fuelType ?? this.fuelType,
      transmission: transmission ?? this.transmission,
      driveSystem: driveSystem ?? this.driveSystem,
      litters: litters ?? this.litters,
      cylinders: cylinders ?? this.cylinders,
      engineAspirated: engineAspirated ?? this.engineAspirated,
      kilometresType: kilometresType ?? this.kilometresType,
      kilometres: kilometres ?? this.kilometres,
      zeroTyping: zeroTyping ?? this.zeroTyping,
      carCondition: carCondition ?? this.carCondition,
      carMakeOrigin: carMakeOrigin ?? this.carMakeOrigin,
      regionalSpecs: regionalSpecs ?? this.regionalSpecs,
      bodyType: bodyType ?? this.bodyType,
      specsTrim: specsTrim ?? this.specsTrim,
      intColor: intColor ?? this.intColor,
      extColor: extColor ?? this.extColor,
      steeringSide: steeringSide ?? this.steeringSide,
      doors: doors ?? this.doors,
      seats: seats ?? this.seats,
      sunRoof: sunRoof ?? this.sunRoof,
      conversationBody: conversationBody ?? this.conversationBody,
      motorWorld: motorWorld ?? this.motorWorld,
      sellingPriceAsking: sellingPriceAsking ?? this.sellingPriceAsking,
      sellingPriceValue: sellingPriceValue ?? this.sellingPriceValue,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      monthlyPriceAsking: monthlyPriceAsking ?? this.monthlyPriceAsking,
      monthlyPriceValue: monthlyPriceValue ?? this.monthlyPriceValue,
      monthlyPrice: monthlyPrice ?? this.monthlyPrice,
      depositAsking: depositAsking ?? this.depositAsking,
      depositValue: depositValue ?? this.depositValue,
      deposit: deposit ?? this.deposit,
      rentType: rentType ?? this.rentType,
      exportPriceAsking: exportPriceAsking ?? this.exportPriceAsking,
      exportPriceValue: exportPriceValue ?? this.exportPriceValue,
      exportPrice: exportPrice ?? this.exportPrice,
      warranty: warranty ?? this.warranty,
      insurance: insurance ?? this.insurance,
      maintenance: maintenance ?? this.maintenance,
      location: location ?? this.location,
      sellingCountry: sellingCountry ?? this.sellingCountry,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      taxVat: taxVat ?? this.taxVat,
      phone: phone ?? this.phone,
      whatsApp: whatsApp ?? this.whatsApp,
      imageFiles: imageFiles ?? this.imageFiles,
      oldImages: oldImages ?? this.oldImages,
    );
  }

  @override
  List<Object?> get props => [
        timestamp,
        postType,
        carMake,
        carModel,
        carTrim,
        modelYear,
        fuelType,
        transmission,
        driveSystem,
        litters,
        cylinders,
        engineAspirated,
        kilometresType,
        kilometres,
        zeroTyping,
        carCondition,
        carMakeOrigin,
        regionalSpecs,
        bodyType,
        specsTrim,
        intColor,
        extColor,
        steeringSide,
        doors,
        seats,
        sunRoof,
        conversationBody,
        motorWorld,
        sellingPriceAsking,
        sellingPriceValue,
        sellingPrice,
        monthlyPriceAsking,
        monthlyPriceValue,
        monthlyPrice,
        depositAsking,
        depositValue,
        deposit,
        rentType,
        exportPriceAsking,
        exportPriceValue,
        exportPrice,
        warranty,
        insurance,
        maintenance,
        location,
        sellingCountry,
        paymentMethod,
        taxVat,
        phone,
        whatsApp,
        imageFiles,
        oldImages,
      ];
}

/// Emitted when the list of plate posts has been loaded from API (GetAllPosts).
class PlatePostsListLoaded extends PostFormState {
  final List<PlatePost> posts;
  PlatePostsListLoaded({required this.posts});

  @override
  List<Object?> get props => [posts];
}

// ─────────────────── Image States ───────────────────

/// Emitted when images change (new pick, remove, etc.).
class PostFormImagesUpdated extends PostFormState {
  final List<File?> newImages;
  final List<String> oldImageUrls;

  PostFormImagesUpdated({
    required this.newImages,
    required this.oldImageUrls,
  });

  @override
  List<Object?> get props => [newImages, oldImageUrls];
}
