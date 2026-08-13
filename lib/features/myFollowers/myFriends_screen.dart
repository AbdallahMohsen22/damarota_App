import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/networking/api_constants.dart';
import '../../core/routing/routes.dart';
import '../../core/shared_constants.dart';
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

import '../myfollowing/model/my_connection_user.dart';

enum DialogAction { yes, cancel }

class MyFriendScreen extends StatefulWidget {
  final String? visitorId;
  final String profileUserId;
  bool isvisitor;
  MyFriendScreen({
    super.key,
    required this.profileUserId,
    this.visitorId,
    required this.isvisitor,
  });

  @override
  State<MyFriendScreen> createState() => _MyFriendScreenState();
}

class _MyFriendScreenState extends State<MyFriendScreen> {
  List<MyConnectionUser> _initialFollowers = [];
  bool _isLoading = true;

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
              onPressed: () => Navigator.of(context).pop(),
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
    final subscriberCubit = context.read<SubscriberFollowerCubit>();
    subscriberCubit.getMyFollowing(widget.profileUserId).then((_) {
      final state = subscriberCubit.state;
      if (state is MyFollowingLoaded) {
        _initialFollowers = state.following;
        context.read<FollowCubit>().initializeFromFriendsList(
          _initialFollowers,
          widget.profileUserId,
        );
      }
      setState(() {
        _isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    AppCubit cubit = AppCubit.get(context);

    return SafeArea(
      child: BlocBuilder<FollowCubit, Map<String, FollowState>>(
        builder: (context, followStates) {
          if (_isLoading) {
            return const Center(child: CupertinoActivityIndicator());
          }

          final visibleFollowers = _initialFollowers.where((f) {
            if (f.id == widget.profileUserId) return false;
            final followState = followStates[f.id];
            return followState?.isFollowing ?? false;
          }).toList();

          if (visibleFollowers.isEmpty) {
            return Center(
              child: Text(
                S.of(context).noFriendsFound,
                style: TextStyles.font13BlackBold(context),
              ),
            );
          }

          return ListView.builder(
            controller: cubit.scrollController,
            physics: const BouncingScrollPhysics(),
            itemCount: visibleFollowers.length,
            itemBuilder: (context, index) {
              final follower = visibleFollowers[index];
              return buildUserTile(
                context,
                imageLogo: follower.imageLogo ?? '',
                name: "${follower.firstName ?? ''} ${follower.lastName ?? ''}",
                userId: follower.id ?? '',
                usersType: follower.usersType,
                profileUserId: widget.profileUserId,
              );
            },
          );
        },
      ),
    );
  }

  Widget buildUserTile(
    BuildContext context, {
    required String imageLogo,
    required String name,
    required String userId,
    required String profileUserId,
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
          if (!widget.isvisitor)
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
                  await followCubit.toggleFollow(profileUserId, userId);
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
