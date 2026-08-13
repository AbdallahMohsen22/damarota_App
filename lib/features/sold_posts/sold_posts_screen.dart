import 'package:animate_do/animate_do.dart';
import 'package:damarota_new/features/sold_posts/sold_cuibt.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/shared_constants.dart';
import '../../core/theming/colors.dart';
import '../../core/theming/styles.dart';
import '../home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';

import '../like_on_post/cuibt/like_post_cuibt.dart';
import '../post/cubit/post_thumbnail_cubit.dart';
import '../post/post_view.dart';
import '../sub_categories/sub_category_screen.dart';
import 'package:damarota_new/generated/l10n.dart';

class SoldPostScreen extends StatefulWidget {
  final String? visitorId;
  final String? profileUserId;
  final bool? isvisitor;

  const SoldPostScreen({
    super.key,
    this.visitorId,
    this.profileUserId,
    this.isvisitor = false,
  });

  @override
  State<SoldPostScreen> createState() => _SoldPostScreenState();
}

class _SoldPostScreenState extends State<SoldPostScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.profileUserId != null) {
      context.read<AddPostOnSoldCubit>().fetchSoldPosts(widget.profileUserId!);
    } else {
      debugPrint('userId is null! Cannot fetch sold posts.');
    }
  }

  Future<void> _refreshSoldPosts() async {
    if (widget.profileUserId != null) {
      await context.read<AddPostOnSoldCubit>().fetchSoldPosts(
        widget.profileUserId!,
      );
    }
  }

  // ✅ يترجم الـ error code الراجع من الكوبيت لنص محلي (عربي/إنجليزي)
  String _translateErrorCode(BuildContext context, String code) {
    switch (code) {
      case 'failedToMoveToSold':
        return S.of(context).failedToMoveToSold;
      case 'failedToRestoreFromSold':
        return S.of(context).failedToRestoreFromSold;
      case 'failedToLoadSoldPosts':
        return S.of(context).failedToLoadSoldPosts;
      case 'errUnexpectedOccurred':
        return S.of(context).errUnexpectedOccurred;
      case 'errNetworkError':
        return S.of(context).errNetworkError;
      default:
        return S.of(context).serverErrorTryAgain;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AddPostOnSoldCubit, AddPostOnSoldStates>(
      listener: (context, state) {
        if (state is RemovePostFromSoldSuccess) {
          Constants.showToast(msg: S.of(context).postRemovedFromSoldSuccess);

          final profileCubit = context.read<GetProfileCubit>();
          final user = profileCubit.userProfile;

          if (user != null) {
            final newPostsCount = (user.countPosts ?? 0) + 1;
            final newSoldCount =
                (user.countPostSold != null && user.countPostSold! > 0)
                ? user.countPostSold! - 1
                : 0;

            profileCubit.updatePostAndSoldCounts(
              countPosts: newPostsCount,
              countSold: newSoldCount,
            );
          }
        } else if (state is AddPostOnSoldError) {
          Constants.showToast(
            msg: _translateErrorCode(context, state.error),
            color: Colors.red,
          );
        }
      },
      child: SafeArea(
        child: RefreshIndicator(
          backgroundColor: ColorsManager.softGold(context),
          onRefresh: _refreshSoldPosts,
          child: BlocBuilder<AddPostOnSoldCubit, AddPostOnSoldStates>(
            builder: (context, state) {
              if (state is AddPostOnSoldInitial ||
                  state is AddPostOnSoldLoading ||
                  state is FetchSoldPostsLoading ||
                  state is RemovePostFromSoldLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is FetchSoldPostsSuccess ||
                  state is RemovePostFromSoldSuccess) {
                final posts = (state is FetchSoldPostsSuccess)
                    ? state.soldPosts
                    : (state as RemovePostFromSoldSuccess).updatedSoldPosts;

                if (posts.isEmpty) {
                  return Center(
                    child: Text(
                      S.of(context).noSoldPostsFound,
                      style: TextStyles.font13BlackBold(context),
                    ),
                  );
                }

                return ListView.builder(
                  scrollCacheExtent: ScrollCacheExtent.pixels(500),
                  itemCount: posts.length,
                  itemBuilder: (context, index) {
                    final post = posts[index];
                    return FadeInLeft(
                      child: widget.isvisitor == true
                          ? BlocProvider(
                              create: (_) => PostThumbnailCubit(dio),
                              child: PostView(
                                index: index,
                                listLenth: posts.length,
                                postModel: post,
                                isTurbo: true,
                                postsToShow: posts,
                              ),
                            )
                          : BlocProvider(
                              create: (_) => PostThumbnailCubit(dio),
                              child: PostView(
                                index: index,
                                listLenth: posts.length,
                                postModel: post,
                                issold: true,
                                isProfile: true,
                                postsToShow: posts,
                              ),
                            ),
                    );
                  },
                );
              } else if (state is FetchSoldPostsError) {
                return Center(
                  child: Text(
                    state.message.isNotEmpty
                        ? _translateErrorCode(context, state.message)
                        : S.of(context).checkYourConnection,
                    style: TextStyles.font13BlackBold(
                      context,
                    ).copyWith(color: Colors.red),
                  ),
                );
              }
              return Container();
            },
          ),
        ),
      ),
    );
  }
}
