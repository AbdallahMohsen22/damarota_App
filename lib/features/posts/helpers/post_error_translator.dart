import 'package:flutter/material.dart';
import 'package:damarota_new/generated/l10n.dart';
import '../cuibt/post_error_codes.dart';

/// Translates PostCubit's internal error codes into localized,
/// user-facing strings. Call this ONLY from widgets (has BuildContext).
class PostErrorTranslator {
  static String translate(BuildContext context, String code, {String? detail}) {
    switch (code) {
      case PostErrorCodes.fetchPostsFailed:
        return S.of(context).errFetchPostsFailed(detail ?? '');
      case PostErrorCodes.fetchPostsUnexpected:
        return S.of(context).errUnexpectedWithDetail(detail ?? '');

      case PostErrorCodes.savedPostsFailed:
        return S.of(context).errFailedToLoadSavedPosts;
      case PostErrorCodes.savedPostsNetworkError:
        return S.of(context).errNetworkError;
      case PostErrorCodes.savedPostsUnexpected:
        return S.of(context).errUnexpectedOccurred;

      case PostErrorCodes.likedPostsFailed:
        return S.of(context).errUnexpectedOccurred;

      case PostErrorCodes.soldPostsFailed:
        return S.of(context).errUnexpectedOccurred;
      case PostErrorCodes.soldPostsUnexpected:
        return S.of(context).errUnexpectedOccurred;

      case PostErrorCodes.todayMotorsEmpty:
        return S.of(context).errNoTodayMotorsFound;
      case PostErrorCodes.todayMotorsOffline:
        return S.of(context).errNoTodayMotorsOffline;

      case PostErrorCodes.featureFailed:
        return S.of(context).errFeaturePostFailed;
      case PostErrorCodes.featureUnexpected:
        return S.of(context).errFeaturingUnexpected;

      case PostErrorCodes.refreshOnce24h:
        return S.of(context).errRefreshOnce24h;
      case PostErrorCodes.refreshFailed:
        return S.of(context).errRefreshFailedGeneric;

      case PostErrorCodes.userIdNotAvailable:
        return S.of(context).userIdNotAvailable;

      default:
        // Fallback: unknown code, show as-is (shouldn't normally happen)
        return code;
    }
  }
}
