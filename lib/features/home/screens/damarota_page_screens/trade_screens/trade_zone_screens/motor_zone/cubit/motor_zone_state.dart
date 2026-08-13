
import '../../../../../../../post/model/post_model.dart';


// ✅ الحالة الأساسية
abstract class MotorZoneState {}

// 1. ✅ الحالة الأولية
class MotorZoneInitial extends MotorZoneState {}

// 2. ✅ جارٍ التحميل
class MotorZoneGetAllPostsLoadingState extends MotorZoneState {}

// 3. ✅ تم التحميل بنجاح
class MotorZoneGetAllPostsSuccessState extends MotorZoneState {}
class MotorZoneGetAllPostsUpdatedState extends MotorZoneState {
  final List<Post> posts;

   MotorZoneGetAllPostsUpdatedState({required this.posts});
}

// 4. ✅ حدث خطأ أثناء التحميل
class MotorZoneGetAllPostsErrorState extends MotorZoneState {
  final String errorMessage;
  MotorZoneGetAllPostsErrorState({required this.errorMessage});
}

// 5. ✅ تم تطبيق الفلاترة
class PostsFiltered extends MotorZoneState {
  final List<Post> filteredPosts;
  final String filterType;
  final String filterCondition;

  PostsFiltered({
    required this.filteredPosts,
    required this.filterType,
    required this.filterCondition,
  });
}









// import '../../../../../../../post/model/post_model.dart';
//
// abstract class MotorZoneState {}
//
// // ✅ الحالة الأساسية
//
//
//
// // 1. ✅ الحالة الأولية
// class MotorZoneInitial extends MotorZoneState {}
//
// // 2. ✅ جارٍ التحميل
// class MotorZoneGetAllPostsLoadingState extends MotorZoneState {}
//
// // 3. ✅ تم التحميل بنجاح
// class MotorZoneGetAllPostsSuccessState extends MotorZoneState {}
//
// // 4. ✅ حدث خطأ أثناء التحميل
// class MotorZoneGetAllPostsErrorState extends MotorZoneState {
//   final String errorMessage;
//   MotorZoneGetAllPostsErrorState({required this.errorMessage});
// }
//
// // 5. ✅ تم تطبيق الفلاترة
// class PostsFiltered extends MotorZoneState {
//   final List<Post> filteredPosts;
//   final String filterType;
//   final String filterCondition;
//
//   PostsFiltered({
//     required this.filteredPosts,
//     required this.filterType,
//     required this.filterCondition,
//   });
// }















//
// abstract class MotorZoneState {}
//
// class MotorZoneInitial extends MotorZoneState {}
// class MotorZoneGetAllPostsLoadingState extends MotorZoneState {}
// class MotorZoneGetAllPostsSuccessState extends MotorZoneState {}
// class MotorZoneGetAllPostsErrorState extends MotorZoneState {
//   final String errorMessage;
//
//   MotorZoneGetAllPostsErrorState({required this.errorMessage});
// }
