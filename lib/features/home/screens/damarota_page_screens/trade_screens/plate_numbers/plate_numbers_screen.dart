import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/core/widgets/damarota_logo.dart';
import 'package:damarota_new/features/home/cubit/app_cubit/app_cubit.dart';
import 'package:damarota_new/features/post_plate_jobs_form/plate/cubit/plate_like_cubit.dart';
import 'package:damarota_new/features/post_plate_jobs_form/plate/cubit/plate_post_form_cubit.dart';
import 'package:damarota_new/features/post_plate_jobs_form/cubit/post_form_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'widgets/plate_post_card.dart';

class PlateNumbersScreen extends StatelessWidget {
  const PlateNumbersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => PlatePostFormCubit()..fetchAllPlatePosts()),
        BlocProvider(create: (context) => PlateLikeCubit()),
      ],
      child: const _PlateNumbersContent(),
    );
  }
}

class _PlateNumbersContent extends StatelessWidget {
  const _PlateNumbersContent();

  @override
  Widget build(BuildContext context) {
    AppCubit appCubit = AppCubit.get(context);

    return Scaffold(
      appBar: AppBar(
        title: const DamarotaAppBarLogo(),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              'Plate Numbers',
              style: TextStyles.font18BlackBold(context),
            ),
          )
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<PlatePostFormCubit, PostFormState>(
          builder: (context, state) {
            if (state is PostFormLoadingState) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is PostFormErrorState) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        state.errorMessage,
                        textAlign: TextAlign.center,
                        style: TextStyles.font14BlackBold(context),
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () {
                          context.read<PlatePostFormCubit>().fetchAllPlatePosts();
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }
            if (state is PlatePostsListLoaded) {
              final posts = state.posts;
              context.read<PlateLikeCubit>().ensureStateForPlatePosts(posts);
              if (posts.isEmpty) {
                return Center(
                  child: Text(
                    'No plate posts yet',
                    style: TextStyles.font16BlackBold(context),
                  ),
                );
              }
              return ListView.builder(
                controller: appCubit.scrollController,
                itemCount: posts.length,
                itemBuilder: (context, index) {
                  return PlatePostCard(post: posts[index]);
                },
              );
            }
            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }
}
