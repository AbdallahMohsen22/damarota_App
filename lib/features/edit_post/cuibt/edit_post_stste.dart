import 'dart:io';

abstract class EditPostState {}

class EditPostInitial extends EditPostState {}

// 🔁 حالة تهيئة البيانات عند فتح الصفحة
class EditPostDataInitializing extends EditPostState {}

// ✅ حالة نجاح تهيئة البيانات
class EditPostDataInitialized extends EditPostState {}

// 📤 حالة رفع أو تعديل الإعلان
class EditPostLoadingState extends EditPostState {}
class EditPostLoaded extends EditPostState {}

// ✅ حالة نجاح تعديل الإعلان
class EditPostSuccessState extends EditPostState {}
// class EditPostImageUpdated extends EditPostState {}
class EditPostDataUpdated extends EditPostState {
  final List<File?> newImages;
  final List<String> oldImageUrls;

  EditPostDataUpdated({
    required this.newImages,
    required this.oldImageUrls,
  });
}

// ❌ حالة فشل تعديل الإعلان
class EditPostErrorState extends EditPostState {
  final String errorMessage;

  EditPostErrorState({required this.errorMessage});
}

// 🖼️ حالة تحميل صورة أو أكثر
class EditPostImageUploadingState extends EditPostState {}

class EditPostSellingPriceediteUpdated extends EditPostState {}
class EditPostMonthlyPriceUpdated extends EditPostState {}
class EditPostExportPriceediteUpdated extends EditPostState {}
class EditPostSellingPriceAskingUpdated extends EditPostState {}
class EditPostmonthlyPriceAskingUpdated extends EditPostState {}
class EditPostExportPriceAskingUpdated extends EditPostState {}

// ✅ حالة نجاح رفع الصور
class EditPostImagesUploadedState extends EditPostState {}

// ❌ حالة فشل رفع الصور
class EditPostImagesUploadErrorState extends EditPostState {
  final String errorMessage;

  EditPostImagesUploadErrorState({required this.errorMessage});
}

