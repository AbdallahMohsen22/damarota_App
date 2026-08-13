import 'package:damarota_new/features/post/post_view.dart';
import 'package:damarota_new/features/posts/cuibt/post_cuibt.dart';
import 'package:damarota_new/features/posts/cuibt/post_state.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theming/styles.dart';
import 'package:damarota_new/generated/l10n.dart';

import '../post/cubit/post_thumbnail_cubit.dart';
import '../posts/helpers/post_error_translator.dart';
import '../sub_categories/sub_category_screen.dart';

class MyTodayMotorScreen extends StatefulWidget {
  final String? visitorId;
  final String? profileUserId;
  final bool? isvisitor;
  const MyTodayMotorScreen({
    super.key,
    this.visitorId,
    this.profileUserId,
    this.isvisitor = false,
  });

  @override
  State<MyTodayMotorScreen> createState() => _MyTodayMotorScreenState();
}

class _MyTodayMotorScreenState extends State<MyTodayMotorScreen> {
  late final PostCubit _postCubit;

  @override
  void initState() {
    super.initState();
    _postCubit = PostCubit(Dio());
    _postCubit.fetchTodayMotorsPosts(widget.profileUserId!);
  }

  @override
  void dispose() {
    _postCubit.close();
    super.dispose();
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
              if (state.posts.isEmpty) {
                return Center(
                  child: Text(
                    S.of(context).noTodayMotorsFound,
                    style: TextStyles.font13BlackBold(context),
                  ),
                );
              }
              return ListView.builder(
                itemCount: state.posts.length,
                itemBuilder: (context, index) {
                  final post = state.posts[index];
                  return BlocProvider(
                    create: (_) => PostThumbnailCubit(dio),
                    child: PostView(
                      index: index,
                      isTurbo: true,
                      listLenth: state.posts.length,
                      postModel: post, // Pass the post object here
                      postsToShow: state.posts,
                    ),
                  );
                },
              );
            } else if (state is PostEmpty) {
              return Center(
                child: Text(
                  PostErrorTranslator.translate(context, state.code),
                  style: TextStyles.font13BlackBold(context),
                ),
              );
            } else if (state is PostError) {
              return Center(
                child: Text(
                  PostErrorTranslator.translate(
                    context,
                    state.code,
                    detail: state.detail,
                  ),
                  style: TextStyles.font13BlackBold(context),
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
