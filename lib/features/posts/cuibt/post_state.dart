import '../../post/model/post_model.dart';
import '../model/post_model.dart';

abstract class PostState {}

class PostInitial extends PostState {}

class PostLoading extends PostState {}

class PostLoaded extends PostState {
  final List<Post> posts;

  PostLoaded(this.posts);
}

/// [code] is an internal error code (see PostErrorCodes) — NOT a display string.
/// [detail] holds dynamic data (e.g. status code, exception text) to interpolate
/// into the localized message. Use PostErrorTranslator.translate() in the UI.
class PostError extends PostState {
  final String code;
  final String? detail;

  PostError(this.code, {this.detail});
}

class PostEmpty extends PostState {
  final String code;
  PostEmpty(this.code);
}

class FeatureLoading extends PostState {}

class FeatureSuccess extends PostState {
  final String msg;
  FeatureSuccess({required this.msg});
}

/// [code] is an internal error code — translate via PostErrorTranslator.
class FeatureFailed extends PostState {
  final String? code;
  FeatureFailed({this.code});
}

class RefreshLoading extends PostState {}

class RefreshSuccess extends PostState {
  final String msg;
  RefreshSuccess({required this.msg});
}

/// [code] is an internal error code — translate via PostErrorTranslator.
class RefreshFailed extends PostState {
  final String? code;
  RefreshFailed({this.code});
}
