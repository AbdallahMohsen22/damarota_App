
abstract class AddPostState {}

class AddPostInitial extends AddPostState {}

class AddPostLoadingState extends AddPostState {}
class AddPostSuccessState extends AddPostState {}

class AddPostPreviewState extends AddPostState {}
class AddPostImagesResetState extends AddPostState {}
class AddPostDataInitialized extends AddPostState {}
class SellingPriceUpdated extends AddPostState {}
class MonthlyPriceUpdated extends AddPostState {}
class ExportPriceediteUpdated extends AddPostState {}
class SellingPriceAskingUpdated extends AddPostState {}
class monthlyPriceAskingUpdated extends AddPostState {}
class ExportPriceAskingUpdated extends AddPostState {}


class AddPostErrorState extends AddPostState {
  final String errorMessage;

  AddPostErrorState({required this.errorMessage});
}
// class EditPostLoadingState extends   AddPostState {}
// class EditPostSuccessState extends   AddPostState {}
// class EditPostErrorState extends   AddPostState {
//   final String errorMessage;
//
//   EditPostErrorState({required this.errorMessage});
// }