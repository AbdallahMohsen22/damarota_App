import 'dart:io';
import 'dart:math' as math;

import 'package:damarota_new/core/shared_constants.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/networking/api_constants.dart';
import '../../core/theming/colors.dart';
import '../../core/theming/styles.dart';
import '../../core/widgets/app_text_booton.dart';
import '../../core/widgets/reusableborderedimage.dart';
import '../follow/follow_cuibt.dart';
import '../get_all_subscribers/cuibt/all_subscriber_cuibt.dart';
import '../get_all_subscribers/cuibt/all_subscriber_state.dart';
import '../home/cubit/app_cubit/app_cubit.dart';
import '../home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import 'package:damarota_new/generated/l10n.dart';

enum DialogAction { yes, cancel }

class MyFollowingScreen extends StatefulWidget {
  final String? visitorId;
  final String? profileUserId;
  final bool? isvisitor;

  const MyFollowingScreen({
    super.key,
    this.visitorId,
    this.profileUserId,
    this.isvisitor = false,
  });

  @override
  State<MyFollowingScreen> createState() => _MyFollowingScreenState();
}

class _MyFollowingScreenState extends State<MyFollowingScreen> {
  Future<DialogAction?> showConfirmDialog(BuildContext context) async {
    return showDialog<DialogAction>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: Text(
            S.of(context).unfollow,
            style: TextStyles.font16BlackBold(context),
          ),
          content: Text(
            S.of(context).confirmUnfollowUser,
            style: TextStyles.font13DarkBlueRegular(context),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: Navigator.of(context).pop,
              child: Text(
                S.of(context).cancel,
                style: TextStyles.font13BlackBold(context),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(DialogAction.yes);
              },
              child: Text(
                S.of(context).yes,
                style: TextStyles.font14RedBold(context),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    context.read<SubscriberFollowerCubit>().getMyFollowing(
      widget.profileUserId!,
    );
  }

  @override
  Widget build(BuildContext context) {
    AppCubit cubit = AppCubit.get(context);
    return SafeArea(
      child: BlocConsumer<SubscriberFollowerCubit, SubscriberState>(
        listener: (context, state) {
          if (state is MyFollowingError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.error)));
          }
        },
        builder: (context, state) {
          if (state is MyFollowingLoading) {
            return const Center(child: CupertinoActivityIndicator());
          } else if (state is MyFollowingLoaded) {
            if (state.following.isEmpty) {
              return Center(
                child: Text(
                  S.of(context).noFollowingFound,
                  style: TextStyles.font13BlackBold(context),
                ),
              );
            }

            // 🔥 تهيئة FollowCubit بالقائمة الحالية
            context.read<FollowCubit>().initializeFromFollowingList(
              state.following,
              widget.profileUserId!,
            );

            return ListView.builder(
              controller: cubit.scrollController,
              physics: const BouncingScrollPhysics(),
              itemCount: state.following.length,
              itemBuilder: (context, index) {
                final follower = state.following[index];
                // ✅ FIX: كان بيقارن بـ `uId` بدل صاحب البروفايل اللي بنعرض
                // متابعينه (widget.profileUserId).
                if (widget.profileUserId == follower.id) return Container();

                return BlocBuilder<FollowCubit, Map<String, FollowState>>(
                  builder: (context, followStateMap) {
                    final followState = followStateMap[follower.id];

                    if (followState == null || !followState.isFollowing) {
                      return Container(); // ❌ إخفاء المستخدم
                    }

                    return buildUserTile(
                      context,
                      imageLogo: follower.imageLogo!,
                      name:
                          "${follower.firstName ?? ''} ${follower.lastName ?? ''}",
                      userId: follower.id!,
                      usersType: follower.usersType,
                    );
                  },
                );
              },
            );
          } else if (state is MyFollowingError) {
            return Center(child: Text(state.error));
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget buildUserTile(
    BuildContext context, {
    required String imageLogo,
    required String name,
    required String userId,
    String? usersType,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.0.w, vertical: 2.0.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => goToUserProfile(
              context,
              profileUserId: userId,
              usersType: usersType,
            ),
            child: ReusableBorderedImage(
              imageUrl: "${ApiConstants.imageApi}$imageLogo",
              size: 40,
            ),
          ),
          SizedBox(width: 10.0.w),
          Expanded(
            child: GestureDetector(
              onTap: () => goToUserProfile(
                context,
                profileUserId: userId,
                usersType: usersType,
              ),
              child: Text(
                name,
                style: TextStyles.font15BlackBold(context),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          AppTextButton(
            buttonText: S.of(context).remove,
            textStyle: TextStyles.font10exBold(context),
            buttonWidth: 90,
            buttonHeight: 40,
            horizontalPadding: 8,
            verticalPadding: 8,
            borderRadius: 8,
            onPressed: () async {
              final followCubit = context.read<FollowCubit>();
              final profileCubit = context.read<GetProfileCubit>();
              final action = await showConfirmDialog(context);

              if (action == DialogAction.yes) {
                await followCubit.toggleFollow(uId!, userId);

                final followState = followCubit.state[userId];
                final isNowFollowing = followState?.isFollowing ?? false;

                final currentProfile = profileCubit.userProfile;
                if (currentProfile != null) {
                  final currentCount = currentProfile.followedCount ?? 0;
                  profileCubit.updateFollowCounts(
                    followingCount: isNowFollowing
                        ? currentCount + 1
                        : currentCount - 1,
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }
}
