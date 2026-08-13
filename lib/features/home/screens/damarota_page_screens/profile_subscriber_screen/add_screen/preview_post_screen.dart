import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../core/theming/styles.dart';
import '../../../../../../core/widgets/damarota_logo.dart';
import '../../../../../post/cubit/post_thumbnail_cubit.dart';
import '../../../../../post/model/post_model.dart';
import '../../../../../post/post_view.dart';

class PreviewPostScreen extends StatelessWidget {
  final Post post;

  const PreviewPostScreen({Key? key, required this.post}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        centerTitle: false,
        titleSpacing: -5.w,
        automaticallyImplyLeading: false,
        leadingWidth: 30.w,
        title: const DamarotaAppBarLogo(),
        actions: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 15.w),
            child: Text(
              'Preview Post',
              style: TextStyles.font14BlackBold(context),
            ),
          ),
          SizedBox(width: 2.w),
        ],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: BlocProvider(
          create: (_) => PostThumbnailCubit(Dio()),
          child: PostView(
            postModel: post,
            index: 0,
            listLenth: 1,
            postsToShow: [post],
            // it's not a real post yet, so no like/save/share icons
            ispreview: true,
          ),
        ),
      ),
    );
  }
}
