part of 'categorycar_cubit.dart';


@immutable
abstract class CategoryCarState {}

// ====================[ Initial State ]====================
class CategoryCarInitial extends CategoryCarState {}

// ====================[ Loading State ]====================
class CategoryCarLoading extends CategoryCarState {}

// ====================[ Success States ]====================


/// حالة نجاح جلب إحصائيات عدد الإعلانات لكل BodyCategory
class CategoryCarStatsSuccess extends CategoryCarState {
  final Map<String, int> statistics;
  final int totalPosts;

  CategoryCarStatsSuccess({
    required this.statistics,
    required this.totalPosts,
  });
}

class CategoryCarStatsError extends CategoryCarState {
  final String message;

  CategoryCarStatsError(this.message);
}













