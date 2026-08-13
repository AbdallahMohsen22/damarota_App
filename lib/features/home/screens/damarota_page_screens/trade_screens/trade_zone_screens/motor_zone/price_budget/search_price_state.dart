part of 'search_price_cubit.dart';

@immutable
abstract class SearchPriceState {}

class SearchPriceInitial extends SearchPriceState {}

class SearchPriceLoading extends SearchPriceState {}

class SearchPricePreviewLoaded extends SearchPriceState {
  final List<Post> posts;
  SearchPricePreviewLoaded(this.posts);
}

class SearchPriceSuccess extends SearchPriceState {
  final List<Post> posts;
  SearchPriceSuccess(this.posts);
}

class SearchPriceError extends SearchPriceState {
  final String message;
  SearchPriceError(this.message);
}
