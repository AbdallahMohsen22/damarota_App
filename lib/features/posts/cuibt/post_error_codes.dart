/// Internal error codes used by PostCubit.
/// These are NOT user-facing strings — they must never be shown directly.
/// The UI layer translates them via PostErrorTranslator using context.
class PostErrorCodes {
  static const String fetchPostsFailed = 'fetchPostsFailed';
  static const String fetchPostsUnexpected = 'fetchPostsUnexpected';

  static const String savedPostsFailed = 'savedPostsFailed';
  static const String savedPostsNetworkError = 'savedPostsNetworkError';
  static const String savedPostsUnexpected = 'savedPostsUnexpected';

  static const String likedPostsFailed = 'likedPostsFailed';

  static const String soldPostsFailed = 'soldPostsFailed';
  static const String soldPostsUnexpected = 'soldPostsUnexpected';

  static const String todayMotorsEmpty = 'todayMotorsEmpty';
  static const String todayMotorsOffline = 'todayMotorsOffline';

  static const String featureFailed = 'featureFailed';
  static const String featureUnexpected = 'featureUnexpected';

  static const String refreshOnce24h = 'refreshOnce24h';
  static const String refreshFailed = 'refreshFailed';

  static const String userIdNotAvailable = 'userIdNotAvailable';
}
