import 'package:animate_do/animate_do.dart';
import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/shared_constants.dart';

import '../../core/theming/colors.dart';
import '../../core/theming/styles.dart';
import '../follow/follow_cuibt.dart';
import '../home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import '../like_on_post/cuibt/like_post_cuibt.dart';
import '../post/cubit/post_thumbnail_cubit.dart';
import '../post/post_view.dart';
import '../post/widgets/full_post_overlay.dart';
import '../post/widgets/grid_post_card.dart';
import '../posts/helpers/post_error_translator.dart';
import '../sold_posts/sold_cuibt.dart';
import '../sub_categories/sub_category_screen.dart';
import 'cuibt/post_cuibt.dart';
import 'cuibt/post_state.dart';
import 'package:damarota_new/generated/l10n.dart';

class PostScreen extends StatefulWidget {
  final bool isProfile;
  final String? visitorId;
  final String? profileUserId;
  final bool isvisitor;
  final bool isGridView;

  const PostScreen({
    super.key,
    this.isProfile = false,
    this.visitorId,
    this.profileUserId,
    this.isvisitor = false,
    this.isGridView = false,
  });

  @override
  State<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends State<PostScreen> {
  @override
  void initState() {
    super.initState();

    if (widget.profileUserId != null) {
      context.read<PostCubit>().fetchPosts(widget.profileUserId!);
    } else {
      debugPrint('userId is null! Cannot fetch posts.');
    }
  }

  Future<void> _refreshPosts() async {
    if (widget.profileUserId != null) {
      await context.read<PostCubit>().fetchPosts(widget.profileUserId!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AddPostOnSoldCubit, AddPostOnSoldStates>(
      listener: (context, state) {
        if (state is AddPostOnSoldSuccess) {
          Constants.showToast(msg: S.of(context).postAddedToSoldSuccess);

          final profileCubit = context.read<GetProfileCubit>();

          final user = profileCubit.userProfile;
          if (user != null) {
            final newPostsCount = (user.countPosts ?? 0) - 1;
            final newSoldCount = (user.countPostSold ?? 0) + 1;

            profileCubit.updatePostAndSoldCounts(
              countPosts: newPostsCount,
              countSold: newSoldCount,
            );
          }

          Navigator.pop(context);
        } else if (state is AddPostOnSoldError) {
          Constants.showToast(
            msg: S.of(context).failedToAddPostToSold,
            color: Colors.red,
          );
        }
      },
      child: SafeArea(
        child: CustomRefreshIndicator(
          onRefresh: _refreshPosts,
          builder: (context, child, controller) {
            return Stack(
              alignment: Alignment.topCenter,
              children: [
                if (controller.value > 0)
                  Positioned(
                    top: 20,
                    child: Transform.rotate(
                      angle: controller.value * 6.3,
                      child: Image.asset(
                        'assets/images/Refresh  png (1).png',
                        width: 45,
                        height: 45,
                      ),
                    ),
                  ),
                Transform.translate(
                  offset: Offset(0, controller.value * 80),
                  child: child,
                ),
              ],
            );
          },
          child: BlocBuilder<PostCubit, PostState>(
            builder: (context, state) {
              if (state is PostInitial || state is PostLoading) {
                return const Center(child: CupertinoActivityIndicator());
              } else if (state is PostLoaded) {
                if (state.posts.isEmpty) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.7,
                        child: Center(
                          child: Text(
                            S.of(context).noPostsFound,
                            style: TextStyles.font13BlackBold(context),
                          ),
                        ),
                      ),
                    ],
                  );
                }
                if (widget.isGridView) {
                  return GridView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(8),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 0.78,
                        ),
                    itemCount: state.posts.length,
                    itemBuilder: (context, index) {
                      return GridPostCard(
                        postModel: state.posts[index],
                        onTap: () => showFullPostOverlay(
                          context,
                          posts: state.posts,
                          initialIndex: index,
                          isProfile: widget.isProfile,
                          isvisitor: widget.isvisitor,
                        ),
                      );
                    },
                  );
                }

                return ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  cacheExtent: 500,
                  itemCount: state.posts.length,
                  itemBuilder: (context, index) {
                    final post = state.posts[index];

                    return FadeInLeft(
                      child: BlocProvider(
                        create: (_) => PostThumbnailCubit(dio),
                        child: PostView(
                          isvisitor: widget.isvisitor,
                          index: index,
                          listLenth: state.posts.length,
                          postModel: post,
                          isProfile: widget.isProfile,
                          postsToShow: state.posts,
                        ),
                      ),
                    );
                  },
                );
              } else if (state is PostError) {
                final message = PostErrorTranslator.translate(
                  context,
                  state.code,
                  detail: state.detail,
                );
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.7,
                      child: Center(
                        child: Text(
                          message.isNotEmpty
                              ? message
                              : S.of(context).checkYourConnection,
                          style: TextStyles.font13BlackBold(
                            context,
                          ).copyWith(color: Colors.red),
                        ),
                      ),
                    ),
                  ],
                );
              }
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [SizedBox(height: 1)],
              );
            },
          ),
        ),
      ),
    );
  }
}
