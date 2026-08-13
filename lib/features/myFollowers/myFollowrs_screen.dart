// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:damarota_new/core/shared_constants.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import '../../core/networking/api_constants.dart';
// import '../../core/theming/colors.dart';
// import '../../core/theming/styles.dart';
// import '../../core/widgets/app_text_booton.dart';
// import '../../core/widgets/reusableborderedimage.dart';
// import '../follow/follow_cuibt.dart';
// import '../get_all_subscribers/cuibt/all_subscriber_cuibt.dart';
// import '../get_all_subscribers/cuibt/all_subscriber_state.dart';

// import '../home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
// import 'package:damarota_new/generated/l10n.dart';

// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:cached_network_image/cached_network_image.dart';

// class MyFollowersscreen extends StatefulWidget {
//   const MyFollowersscreen({super.key});

//   @override
//   State<MyFollowersscreen> createState() => _MyFollowersscreenState();
// }

// class _MyFollowersscreenState extends State<MyFollowersscreen> {
//   // تأكد أن uId معرف في مكان مناسب

//   @override
//   void initState() {
//     super.initState();
//     context.read<SubscriberFollowerCubit>().loadFollowersAndFollowing(uId!);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//         child: BlocConsumer<SubscriberFollowerCubit, SubscriberState>(
//       listener: (context, state) {
//         if (state is MyFollowersAndFollowingLoaded) {
//           // تهيئة FollowCubit مرة واحدة بناءً على قائمة الذين تتابعهم فقط
//           context.read<FollowCubit>().initializeFromAllFollowers(
//                 state.followers,
//                 uId!,
//                 state.following,
//               );
//         }

//         if (state is MyFollowerError) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text(state.error)),
//           );
//         }
//       },
//       builder: (context, state) {
//         if (state is MyFollowerLoading) {
//           return const Center(child: CircularProgressIndicator());
//         } else if (state is MyFollowersAndFollowingLoaded) {
//           final followers = state.followers;

//           if (followers.isEmpty) {
//             return Center(child: Text(S.of(context).noFollowersFound));
//           }

//           return ListView.builder(
//             itemCount: followers.length,
//             itemBuilder: (context, index) {
//               final follower = followers[index];

//               if (follower.id == uId) return const SizedBox.shrink();

//               final isFollowing = context
//                       .watch<FollowCubit>()
//                       .state[follower.id]
//                       ?.isFollowing ??
//                   false;

//               return buildUserTile(
//                 context,
//                 imageLogo: follower.imageLogo ?? '',
//                 name: "${follower.firstName ?? ''} ${follower.lastName ?? ''}",
//                 userId: follower.id!,
//                 showFollowBack: !isFollowing,
//               );
//             },
//           );
//         } else if (state is MyFollowerError) {
//           return Center(child: Text(state.error));
//         }

//         // حالة ابتدائية أو غير معروفة
//         return const SizedBox.shrink();
//       },
//     ));
//   }

//   Widget buildUserTile(
//     BuildContext context, {
//     required String imageLogo,
//     required String name,
//     required String userId,
//     bool showFollowBack = false,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//       child: Row(
//         children: [
//           ReusableBorderedImage(
//             imageUrl: "${ApiConstants.imageApi}$imageLogo",
//             size: 40,
//           ),
//           // ClipRRect(
//           //   borderRadius: BorderRadius.circular(10),
//           //   child:
//           //   CachedNetworkImage(
//           //     imageUrl: "${ApiConstants.imageApi}$imageLogo",
//           //     fit: BoxFit.cover,
//           //     height: 40,
//           //     width: 40,
//           //     placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
//           //     errorWidget: (context, url, error) => const Icon(Icons.error),
//           //   ),
//           // ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               name,
//               style: TextStyles.font15BlackBold(context),
//               overflow: TextOverflow.ellipsis,
//             ),
//           ),
//           if (showFollowBack)
//             AppTextButton(
//               buttonText: S.of(context).followBack,
//               textStyle: TextStyles.font10exBold(context),
//               buttonWidth: 90,
//               buttonHeight: 40,
//               horizontalPadding: 8,
//               verticalPadding: 8,
//               borderRadius: 8,
//               onPressed: () async {
//                 await context.read<FollowCubit>().toggleFollow(uId!, userId);

//                 final currentProfile =
//                     context.read<GetProfileCubit>().userProfile;
//                 if (currentProfile != null) {
//                   context.read<GetProfileCubit>().updateFollowCounts(
//                         followingCount: (currentProfile.followedCount ?? 0) + 1,
//                       );
//                 }
//               },
//             ),

//           // TextButton(
//           //   style: ButtonStyle(
//           //     backgroundColor: MaterialStateProperty.all(ColorsManager.deepGold(context)),
//           //     shape: MaterialStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
//           //     padding: MaterialStateProperty.all(const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
//           //   ),
//           //   onPressed: () async {
//           //     await context.read<FollowCubit>().toggleFollow(uId!, userId);
//           //
//           //     final currentProfile = context.read<GetProfileCubit>().userProfile;
//           //     if (currentProfile != null) {
//           //       context.read<GetProfileCubit>().updateFollowCounts(
//           //         followingCount: (currentProfile.followedCount ?? 0) + 1,
//           //       );
//           //     }
//           //   },
//           //   child: Text("Follow Back", style: TextStyles.font10exBold(context)),
//           // ),
//         ],
//       ),
//     );
//   }
// }

import 'package:cached_network_image/cached_network_image.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/networking/api_constants.dart';
import '../../core/theming/colors.dart';
import '../../core/theming/styles.dart';
import '../../core/widgets/app_text_booton.dart';
import '../../core/widgets/reusableborderedimage.dart';
import '../follow/follow_cuibt.dart';
import '../get_all_subscribers/cuibt/all_subscriber_cuibt.dart';
import '../get_all_subscribers/cuibt/all_subscriber_state.dart';

import '../get_all_subscribers/model/community_model.dart';
import '../home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import 'package:damarota_new/generated/l10n.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';

class MyFollowersscreen extends StatefulWidget {
  const MyFollowersscreen({super.key});

  @override
  State<MyFollowersscreen> createState() => _MyFollowersscreenState();
}

class _MyFollowersscreenState extends State<MyFollowersscreen> {
  // تأكد أن uId معرف في مكان مناسب

  @override
  void initState() {
    super.initState();
    context.read<SubscriberFollowerCubit>().loadFollowersAndFollowing(uId!);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocConsumer<SubscriberFollowerCubit, SubscriberState>(
        listener: (context, state) {
          if (state is MyFollowersAndFollowingLoaded) {
            context.read<FollowCubit>().initializeFromAllFollowers(
              state.followers
                  .map(
                    (f) => Follower(
                      id: f.id,
                      firstName: f.firstName,
                      lastName: f.lastName,
                      userName: f.userName,
                      imageLogo: f.imageLogo,
                    ),
                  )
                  .toList(),
              uId!,
              state.following
                  .map(
                    (f) => Follower(
                      id: f.id,
                      firstName: f.firstName,
                      lastName: f.lastName,
                      userName: f.userName,
                      imageLogo: f.imageLogo,
                    ),
                  )
                  .toList(),
            );
          }

          if (state is MyFollowerError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.error)));
          }
        },
        builder: (context, state) {
          if (state is MyFollowerLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is MyFollowersAndFollowingLoaded) {
            final followers = state.followers;

            if (followers.isEmpty) {
              return Center(child: Text(S.of(context).noFollowersFound));
            }

            return ListView.builder(
              itemCount: followers.length,
              itemBuilder: (context, index) {
                final follower = followers[index];

                if (follower.id == uId) return const SizedBox.shrink();

                final isFollowing =
                    context
                        .watch<FollowCubit>()
                        .state[follower.id]
                        ?.isFollowing ??
                    false;

                return buildUserTile(
                  context,
                  imageLogo: follower.imageLogo ?? '',
                  name:
                      "${follower.firstName ?? ''} ${follower.lastName ?? ''}",
                  userId: follower.id!,
                  usersType: follower.usersType,
                  showFollowBack: !isFollowing,
                );
              },
            );
          } else if (state is MyFollowerError) {
            return Center(child: Text(state.error));
          }

          // حالة ابتدائية أو غير معروفة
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
    bool showFollowBack = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
          const SizedBox(width: 12),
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
          if (showFollowBack)
            AppTextButton(
              buttonText: S.of(context).followBack,
              textStyle: TextStyles.font10exBold(context),
              buttonWidth: 90,
              buttonHeight: 40,
              horizontalPadding: 8,
              verticalPadding: 8,
              borderRadius: 8,
              onPressed: () async {
                await context.read<FollowCubit>().toggleFollow(uId!, userId);

                final currentProfile = context
                    .read<GetProfileCubit>()
                    .userProfile;
                if (currentProfile != null) {
                  context.read<GetProfileCubit>().updateFollowCounts(
                    followingCount: (currentProfile.followedCount ?? 0) + 1,
                  );
                }
              },
            ),
        ],
      ),
    );
  }
}
