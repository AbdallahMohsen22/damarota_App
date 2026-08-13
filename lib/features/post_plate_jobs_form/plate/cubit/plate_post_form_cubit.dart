import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/features/post_plate_jobs_form/plate/plate_post_create_dto.dart';
import 'package:damarota_new/features/post_plate_jobs_form/plate/plate_posts_service.dart';
import 'package:damarota_new/features/post_plate_jobs_form/cubit/post_form_state.dart';
import 'package:damarota_new/features/post/model/plate_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Cubit for add/edit plate post form.
class PlatePostFormCubit extends Cubit<PostFormState> {
  PlatePostFormCubit([PlatePostsService? service])
      : _service = service ?? PlatePostsService(),
        super(PostFormInitialState());

  /// UAE emirates full name → license plate abbreviation
  static const Map<String, String> _uaeEmirateToPlateCode = {
    'Abu Dhabi': 'AD',
    'Dubai': 'DXB',
    'Sharjah': 'SHJ',
    'Ajman': 'AJM',
    'Umm Al Quwain': 'UAQ',
    'Ras Al Khaimah': 'RAK',
    'Fujairah': 'FUJ',
  };

  static String? _toPlateCityAbbreviation(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final trimmed = v.trim();
    return _uaeEmirateToPlateCode[trimmed] ?? trimmed;
  }

  final PlatePostsService _service;

  // Form fields
  String? plateCity;
  String? plateCode;
  String? plateNumber;
  double? sellingPriceNumber;
  String? priceType;
  bool priceNegotiation = false;
  String? numberType;
  String? plateType;
  bool asking = false;
  bool typingNumder = false;
  String? sellingPriceasking;

  /// SubCategoryId for Plate Numbers (Number Plates under Trade)
  static const int plateSubCategoryId = 3;

  void setPlateCity(String? v) {
    plateCity = v;
    emit(PostFormFieldUpdated());
  }

  void setPlateCode(String? v) {
    plateCode = v;
    emit(PostFormFieldUpdated());
  }

  void setPlateNumber(String? v) {
    plateNumber = v;
    emit(PostFormFieldUpdated());
  }

  void setSellingPriceNumber(double? v) {
    sellingPriceNumber = v;
    emit(PostFormFieldUpdated());
  }

  void setPriceType(String? v) {
    priceType = v;
    emit(PostFormFieldUpdated());
  }

  void setPriceNegotiation(bool v) {
    priceNegotiation = v;
    emit(PostFormFieldUpdated());
  }

  void setNumberType(String? v) {
    numberType = v;
    emit(PostFormFieldUpdated());
  }

  void setPlateType(String? v) {
    plateType = v;
    emit(PostFormFieldUpdated());
  }

  void setAsking(bool v) {
    asking = v;
    emit(PostFormFieldUpdated());
  }

  void setTypingNumder(bool v) {
    typingNumder = v;
    emit(PostFormFieldUpdated());
  }

  void setSellingPriceasking(String? v) {
    sellingPriceasking = v;
    emit(PostFormFieldUpdated());
  }

  PlatePostCreateDTO toDto() {
    final isAsk = asking;
    final cityAbbr = _toPlateCityAbbreviation(plateCity);
    return PlatePostCreateDTO(
      userId: uId,
      subCategoryId: plateSubCategoryId,
      plateCity: cityAbbr?.trim().isEmpty == true ? null : cityAbbr,
      plateCode: plateCode?.trim().isEmpty == true ? null : plateCode,
      plateNumber: plateNumber?.trim().isEmpty == true ? null : plateNumber,
      sellingPriceNumber: sellingPriceNumber,
      priceType: priceType?.trim().isEmpty == true ? null : priceType,
      priceNegotiation: priceNegotiation,
      numberType: numberType?.trim().isEmpty == true ? null : numberType,
      plateType: plateType?.trim().isEmpty == true ? null : plateType,
      asking: isAsk ? (sellingPriceasking ?? 'Ask') : "typing",
      typingNumder: isAsk ? null : sellingPriceNumber,
      sellingPriceasking: sellingPriceasking?.trim().isEmpty == true
          ? null
          : sellingPriceasking,
    );
  }

  /// Load existing post for edit (sets form from API result).
  Future<void> loadPostForEdit(int postId) async {
    if (uId == null) {
      emit(PostFormErrorState(errorMessage: 'User not logged in'));
      return;
    }
    emit(PostFormLoadingState());
    try {
      final data = await _service.getOnePlatePostForUser(postId, uId!);
      final result = data['result'];
      if (result == null || result is! Map<String, dynamic>) {
        emit(PostFormErrorState(errorMessage: 'Post not found'));
        return;
      }
      final post = result['post'];
      if (post == null || post is! Map<String, dynamic>) {
        emit(PostFormErrorState(errorMessage: 'Post data missing'));
        return;
      }
      String? getStr(dynamic key) {
        final v = post[key];
        if (v != null) return v.toString();
        final cap = key is String && key.isNotEmpty
            ? key[0].toUpperCase() + key.substring(1)
            : key;
        final p = post[cap];
        return p != null ? p.toString() : null;
      }

      plateCity = getStr('plateCity');
      plateCode = getStr('plateCode');
      plateNumber = getStr('plateNumber');
      final price = post['sellingPriceNumber'] ?? post['SellingPriceNumber'];
      final typingNum = post['typingNumder'] ?? post['TypingNumder'];
      sellingPriceNumber = price != null
          ? (price is num
              ? price.toDouble()
              : double.tryParse(price.toString()))
          : (typingNum != null
              ? (typingNum is num
                  ? typingNum.toDouble()
                  : double.tryParse(typingNum.toString()))
              : null);
      priceType = getStr('priceType');
      priceNegotiation =
          post['priceNegotiation'] == true || post['PriceNegotiation'] == true;
      numberType = getStr('numberType');
      plateType = getStr('plateType');
      final askingVal = getStr('asking') ?? getStr('Asking');
      asking = askingVal != null && askingVal.trim().isNotEmpty;
      typingNumder = sellingPriceNumber != null;
      sellingPriceasking = getStr('sellingPriceasking');
      emit(PostFormDataLoaded());
    } catch (e) {
      emit(PostFormErrorState(
          errorMessage: e.toString().replaceFirst('Exception: ', '')));
    }
  }

  /// Submit new plate post
  Future<void> submitAdd() async {
    if (uId == null) {
      emit(PostFormErrorState(errorMessage: 'User not logged in'));
      return;
    }
    emit(PostFormLoadingState());
    try {
      await _service.addPlatePost(toDto());

      emit(PostFormSuccessState());
    } catch (e) {
      print("submitAdd ..Failed to add plate post......$e...");
      final msg = _errorMessage(e, fallback: 'Failed to add post');
      emit(PostFormErrorState(errorMessage: msg));
    }
  }

  /// Submit update
  Future<void> submitUpdate(int postId) async {
    if (uId == null) {
      emit(PostFormErrorState(errorMessage: 'User not logged in'));
      return;
    }
    emit(PostFormLoadingState());
    try {
      await _service.updatePlatePost(postId, uId!, toDto());
      emit(PostFormSuccessState());
    } catch (e) {
      final msg = _errorMessage(e, fallback: 'Failed to update post');
      emit(PostFormErrorState(errorMessage: msg));
    }
  }

  /// Fetch all plate posts from API (GetAllPosts) for Plate Numbers screen.
  Future<void> fetchAllPlatePosts() async {
    final userId = uId ?? '';
    emit(PostFormLoadingState());
    try {
      final data = await _service.getAllPlatePosts(userId);
      final result = data['result'];
      if (result == null || result is! List) {
        emit(PlatePostsListLoaded(posts: []));
        return;
      }
      final list = <PlatePost>[];
      for (final item in result) {
        if (item is Map<String, dynamic>) {
          try {
            list.add(PlatePost.fromApiMap(item));
          } catch (_) {}
        }
      }
      emit(PlatePostsListLoaded(posts: list));
    } catch (e) {
      emit(PostFormErrorState(
          errorMessage:
              _errorMessage(e, fallback: 'Failed to load plate posts')));
    }
  }

  static String _errorMessage(Object e, {required String fallback}) {
    if (e is DioException) {
      final res = e.response;
      if (res != null) {
        final data = res.data;
        if (data is Map && data['message'] != null) {
          return data['message'].toString();
        }
        if (data is Map && data['Message'] != null) {
          return data['Message'].toString();
        }
        return '${res.statusCode ?? ''} ${res.statusMessage ?? fallback}';
      }
      return e.message ?? fallback;
    }
    if (e is Exception) {
      return e.toString().replaceFirst('Exception: ', '');
    }
    return fallback;
  }
}
