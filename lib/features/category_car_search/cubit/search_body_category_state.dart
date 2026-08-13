part of 'search_body_category_cubit.dart';

@immutable
abstract class SearchBodyCategoryState {}

// ====================[ Initial State ]====================
class SearchBodyCategoryInitial extends SearchBodyCategoryState {}

// ====================[ Loading State ]====================
class SearchBodyCategoryLoading extends SearchBodyCategoryState {}

// ====================[ Success States ]====================

/// حالة نجاح جلب قائمة البوستات العادية
class SearchBodyCategorySuccess extends SearchBodyCategoryState {
  final List<Post> posts;

  SearchBodyCategorySuccess(this.posts);
}

/// حالة نجاح جلب إحصائيات عدد الإعلانات لكل BodyCategory
class SearchBodyCategoryStatsSuccess extends SearchBodyCategoryState {
  final Map<String, int> statistics;
  final int totalPosts;

  SearchBodyCategoryStatsSuccess({
    required this.statistics,
    required this.totalPosts,
  });
}

class SearchBodyCategoryError extends SearchBodyCategoryState {
  final String message;

  SearchBodyCategoryError(this.message);
}

// ====================[ MotorWord States ]====================

class SearchMotorWordStatsSuccess extends SearchBodyCategoryState {
  final Map<String, int> statistics;
  final int totalPosts;

   SearchMotorWordStatsSuccess({
    required this.statistics,
    required this.totalPosts,
  });

  @override
  List<Object?> get props => [statistics, totalPosts];
}

/// الحالة الابتدائية لجلب إحصائيات الـ MotorWord
class SearchMotorWordInitial extends SearchBodyCategoryState {}

/// حالة التحميل أثناء جلب إحصائيات الـ MotorWord
class SearchMotorWordLoading extends SearchBodyCategoryState {}


/// حالة الخطأ عند جلب إحصائيات الـ MotorWord
class SearchMotorWordError extends SearchBodyCategoryState {
  final String message;

  SearchMotorWordError(this.message);
}











// part of 'search_body_category_cubit.dart';
//
// @immutable
// abstract class SearchBodyCategoryState {}
//
// class SearchBodyCategoryInitial extends SearchBodyCategoryState {}
//
// class SearchBodyCategoryLoading extends SearchBodyCategoryState {}
//
// class SearchBodyCategorySuccess extends SearchBodyCategoryState {
//   final List<Post> posts;
//
//   SearchBodyCategorySuccess(this.posts);
// }
//
// class SearchBodyCategoryError extends SearchBodyCategoryState {
//   final String message;
//
//   SearchBodyCategoryError(this.message);
// }
