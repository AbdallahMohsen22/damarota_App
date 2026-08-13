import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider_plus/carousel_slider_plus.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/trade_screens/trade_zone_screens/motor_zone/model/MotorZonePostModel.dart';
import 'package:damarota_new/features/post/post_view.dart';
import 'package:damarota_new/features/posts/cuibt/post_cuibt.dart';
import 'package:damarota_new/features/posts/cuibt/post_state.dart';
import 'package:damarota_new/features/posts/model/post_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/helpers/spacing.dart';
import '../../core/networking/api_constants.dart';
import '../../core/shared_constants.dart';
import '../../core/theming/colors.dart';
import '../../core/theming/styles.dart';
import '../post/cubit/post_thumbnail_cubit.dart';
import '../post/model/post_model.dart';
import '../share/share_dialog.dart';
import '../sub_categories/sub_category_screen.dart';

class LikedPostScreen extends StatefulWidget {
  const LikedPostScreen({super.key});

  @override
  State<LikedPostScreen> createState() => _LikedPostScreenState();
}

class _LikedPostScreenState extends State<LikedPostScreen> {
  final String? userId = uId;
  late final Post postsModel;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocProvider(
        create: (context) => PostCubit(Dio()),
        child: BlocBuilder<PostCubit, PostState>(
          builder: (context, state) {
            if (state is PostInitial) {
              context.read<PostCubit>().fetchLikedPosts(userId!);
              return const Center(child: CupertinoActivityIndicator());
            } else if (state is PostLoading) {
              return const Center(child: CupertinoActivityIndicator());
            } else if (state is PostLoaded) {
              if (state.posts.isEmpty) {
                // Show "No posts found" message when the list is empty
                return Center(
                  child: Text(
                    "No posts found",
                    style: TextStyles.font13BlackBold(context),
                  ),
                );
              }
              return ListView.builder(
                cacheExtent: 500,
                itemCount: state.posts.length,
                itemBuilder: (context, index) {
                  final post = state.posts[index];
                  // return ListTile(
                  //   title: Text(post.userName),
                  //   subtitle: Text(post.city),
                  // );
                  if (state.posts.isNotEmpty) {
                    return BlocProvider(
                      create: (_) => PostThumbnailCubit(dio),
                      child: PostView(
                        index: index,
                        listLenth: state.posts.length,
                        postModel: post,
                        postsToShow: state.posts,
                      ),
                    );
                  } else if (state.posts.isEmpty) {
                    return Center(
                      child: Text(
                        'No Posts yet',
                        style: TextStyles.font20BlackBold(context),
                      ),
                    );
                  }
                },
              );
            } else if (state is PostError) {
              return const Center(child: Text("Check your connection"));
            }
            return Container();
          },
        ),
      ),
    );
  }
}
