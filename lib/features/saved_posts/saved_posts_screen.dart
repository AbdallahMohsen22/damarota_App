import 'package:damarota_new/features/post/post_view.dart';
import 'package:damarota_new/features/posts/cuibt/post_cuibt.dart';
import 'package:damarota_new/features/posts/cuibt/post_error_codes.dart';
import 'package:damarota_new/features/posts/cuibt/post_state.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:damarota_new/generated/l10n.dart';
import '../../core/theming/styles.dart';
import '../follow/follow_cuibt.dart';
import '../post/cubit/post_thumbnail_cubit.dart';
import '../post/model/post_model.dart';
import '../posts/helpers/post_error_translator.dart';
import '../sub_categories/sub_category_screen.dart';

class SavedPostScreen extends StatefulWidget {
  final bool? isvisitor;
  final String? visitorId;
  final String? profileUserId;
  final VoidCallback? onUnsaveCountChanged;

  const SavedPostScreen({
    super.key,
    this.onUnsaveCountChanged,
    this.isvisitor = false,
    this.visitorId,
    this.profileUserId,
  });

  @override
  State<SavedPostScreen> createState() => _SavedPostScreenState();
}

class _SavedPostScreenState extends State<SavedPostScreen> {
  late PostCubit _postCubit;

  @override
  void initState() {
    super.initState();
    _postCubit = PostCubit(Dio());
    if (widget.profileUserId != null) {
      _postCubit.fetchSavedPosts(widget.profileUserId!);
    } else {
      _postCubit.emit(PostError(PostErrorCodes.userIdNotAvailable));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocProvider.value(
        value: _postCubit,
        child: BlocBuilder<PostCubit, PostState>(
          builder: (context, state) {
            if (state is PostInitial || state is PostLoading) {
              return const Center(child: CupertinoActivityIndicator());
            } else if (state is PostLoaded) {
              final List<Post> posts = state.posts
                  .where((p) => p.post != null)
                  .toList();
              if (posts.isEmpty) {
                return Center(
                  child: Text(
                    S.of(context).noSavedPostsFound,
                    style: TextStyles.font13BlackBold(context),
                  ),
                );
              }

              if (widget.isvisitor!) {
                context.read<FollowCubit>().initializeFromPosts(
                  posts,
                  widget.visitorId!,
                );
              } else {
                context.read<FollowCubit>().initializeFromPosts(
                  posts,
                  widget.profileUserId!,
                );
              }

              return ListView.builder(
                scrollCacheExtent: ScrollCacheExtent.pixels(500),
                itemCount: posts.length,
                itemBuilder: (context, index) {
                  final post = posts[index];
                  return BlocProvider(
                    create: (_) => PostThumbnailCubit(Dio()),
                    child: PostView(
                      index: index,
                      listLenth: posts.length,
                      postModel: post,
                      postsToShow: posts,
                      onUnsave: widget.isvisitor == true
                          ? null
                          : () {
                              final updatedPosts = List<Post>.from(posts)
                                ..removeAt(index);
                              _postCubit.emit(PostLoaded(updatedPosts));
                              widget.onUnsaveCountChanged?.call();
                            },
                    ),
                  );
                },
              );
            } else if (state is PostError) {
              return Center(
                child: Text(
                  PostErrorTranslator.translate(
                    context,
                    state.code,
                    detail: state.detail,
                  ),
                  style: TextStyles.font20BlackBold(context),
                ),
              );
            }

            return Container();
          },
        ),
      ),
    );
  }
}
