// import 'package:damarota_new/core/shared_constants.dart';
// import 'package:damarota_new/core/theming/colors.dart';
// import 'package:damarota_new/features/Get_all_reels/cuibt/all_reels_cuibt.dart';
// import 'package:damarota_new/features/my_beep/cuibt/mention_cuibt.dart';
// import 'package:damarota_new/features/my_beep/cuibt/mention_state.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';

// import '../../core/networking/api_constants.dart';
// import 'package:intl/intl.dart';

// import '../../core/routing/routes.dart';
// import '../../core/theming/styles.dart';
// import '../../core/widgets/reusableborderedimage.dart';
// import '../Get_all_reels/cuibt/all_reels_state.dart';
// import '../Get_all_stories/cuibt/all_stories_cuibt.dart';
// import '../Get_all_stories/cuibt/all_stories_state.dart';
// import '../home/screens/damarota_page_screens/trade_screens/trade_zone_screens/motor_zone.dart';
// import '../home/screens/damarota_page_screens/trade_screens/trade_zone_screens/motor_zone/cubit/motor_zone_cubit.dart';
// import '../reels/model/reels_model.dart';
// import '../sub_categories/sub_category_screen.dart';
// import 'model/mention_model.dart';

// class MyBeepScreen extends StatelessWidget {
//   const MyBeepScreen({Key? key}) : super(key: key);

//   String getRelativeTime(DateTime time) {
//     final now = DateTime.now();
//     final difference = now.difference(time);

//     if (difference.inSeconds < 60) return 'Just now';
//     if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
//     if (difference.inHours < 24) return '${difference.inHours}h ago';
//     if (difference.inDays < 7) return '${difference.inDays}d ago';
//     return DateFormat('MMM d, yyyy').format(time);
//   }

//   @override
//   Widget build(BuildContext context) {
//     print("uId==>from my beep screen>>$uId");
//     final mentionCubit = context.read<MentionCubit>()..getMentions(uId!);
//     return SafeArea(
//       child: BlocConsumer<MentionCubit, MentionState>(
//         listener: (context, state) {
//           if (state is MentionError) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(content: Text(state.message)),
//             );
//           }
//         },
//         builder: (context, state) {
//           if (state is MentionLoading) {
//             return const Center(child: CupertinoActivityIndicator());
//           } else if (state is MentionSuccess) {
//             final mentions = state.mentions;

//             if (mentions!.isEmpty) {
//               return Center(
//                 child: Text(
//                   'No beeps yet.',
//                   style: TextStyles.font18BlackBold(context),
//                 ),
//               );
//             }

//             return RefreshIndicator(
//               onRefresh: () => context.read<MentionCubit>().getMentions(uId!),
//               child: ListView.builder(
//                 padding:
//                     const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
//                 itemCount: mentions.length,
//                 itemBuilder: (context, index) {
//                   final mention = mentions[index];
//                   final isRead = mention.isViewed ?? false;

//                   return Container(
//                     margin: const EdgeInsets.symmetric(vertical: 6),
//                     decoration: BoxDecoration(
//                       color: ColorsManager.moreLightGray(context),
//                       borderRadius: BorderRadius.circular(10),
//                       border: Border.all(
//                         color: ColorsManager.deepGold(context),
//                         width: 1,
//                       ),
//                       boxShadow: [
//                         BoxShadow(
//                           color:
//                               ColorsManager.deepGold(context).withOpacity(0.5),
//                           blurRadius: 5,
//                           offset: const Offset(0, 2),
//                         ),
//                       ],
//                     ),
//                     child: Stack(
//                       children: [
//                         // زر الحذف في الزاوية اليمنى العليا

//                         ListTile(
//                             contentPadding: const EdgeInsets.symmetric(
//                                 horizontal: 12, vertical: 12),
//                             leading: ReusableBorderedImage(
//                               imageUrl:
//                                   '${ApiConstants.imageApi}${mention.userMentionImage ?? mention.ownerImage}',
//                               size: 35,
//                             ),
//                             title: SingleChildScrollView(
//                               scrollDirection: Axis.horizontal,
//                               child: RichText(
//                                 text: TextSpan(
//                                   style: TextStyles.font13BlackRegular(context),
//                                   children: [
//                                     const TextSpan(
//                                       text: 'You ',
//                                       style: TextStyle(
//                                           fontWeight: FontWeight.w600),
//                                     ),
//                                     const TextSpan(text: 'was mentioned in a '),
//                                     TextSpan(
//                                       text: '${mention.type} ',
//                                       style: const TextStyle(
//                                           fontWeight: FontWeight.w700),
//                                     ),
//                                     const TextSpan(text: 'by '),
//                                     TextSpan(
//                                       text:
//                                           '${mention.ownerFirstName ?? ''} ${mention.ownerLastName ?? ''}',
//                                       style: const TextStyle(
//                                           fontWeight: FontWeight.w600),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                             subtitle: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 if (mention.description != null &&
//                                     mention.description!.isNotEmpty)
//                                   Padding(
//                                     padding: const EdgeInsets.only(top: 6),
//                                     child: Text(
//                                       mention.description!,
//                                       maxLines: 2,
//                                       overflow: TextOverflow.ellipsis,
//                                       style: TextStyle(
//                                         fontStyle: FontStyle.italic,
//                                         color: Colors.grey[700],
//                                         fontSize: 13,
//                                       ),
//                                     ),
//                                   ),
//                                 Padding(
//                                   padding: const EdgeInsets.only(top: 6),
//                                   child: Text(
//                                     getRelativeTime(
//                                         mention.beepedAt ?? DateTime.now()),
//                                     style: TextStyle(
//                                       fontSize: 11,
//                                       color: Colors.grey[500],
//                                       fontWeight: FontWeight.w500,
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             onTap: () {}),

//                         Positioned(
//                           top: 6,
//                           right: 6,
//                           child: GestureDetector(
//                             behavior: HitTestBehavior.opaque,
//                             onTap: () {
//                               showDialog(
//                                 context: context,
//                                 builder: (context) => AlertDialog(
//                                   title: const Text('Delete Mention'),
//                                   content: const Text(
//                                       'Are you sure you want to delete this mention?'),
//                                   actions: [
//                                     TextButton(
//                                       onPressed: () =>
//                                           Navigator.of(context).pop(),
//                                       child: const Text('Cancel'),
//                                     ),
//                                     TextButton(
//                                       onPressed: () async {
//                                         Navigator.of(context).pop();

//                                         final cubit =
//                                             context.read<MentionCubit>();
//                                         await cubit.deleteMention(mention);
//                                       },
//                                       child: const Text('Delete',
//                                           style: TextStyle(color: Colors.red)),
//                                     ),
//                                   ],
//                                 ),
//                               );
//                             },
//                             child: const Icon(Icons.delete,
//                                 color: Colors.red, size: 20),
//                           ),
//                         ),

//                         // ✅ علامة صح خضراء في الزاوية اليمنى السفلى إذا مقروء
//                         if (isRead)
//                           Positioned(
//                             bottom: 6,
//                             right: 6,
//                             child: Icon(
//                               Icons.check_circle,
//                               color: ColorsManager.deepGold(context),
//                               size: 18,
//                             ),
//                           ),
//                       ],
//                     ),
//                   );
//                 },
//               ),
//             );
//           } else {
//             return const Center(
//               child: Text(
//                 'Could not load mentions.',
//                 style: TextStyle(color: Colors.grey),
//               ),
//             );
//           }
//         },
//       ),
//     );
//   }
// }

import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/features/Get_all_reels/cuibt/all_reels_cuibt.dart';
import 'package:damarota_new/features/my_beep/cuibt/mention_cuibt.dart';
import 'package:damarota_new/features/my_beep/cuibt/mention_state.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/networking/api_constants.dart';
import 'package:intl/intl.dart';

import '../../core/routing/routes.dart';
import '../../core/theming/styles.dart';
import '../../core/widgets/reusableborderedimage.dart';
import '../Get_all_reels/cuibt/all_reels_state.dart';
import '../Get_all_stories/cuibt/all_stories_cuibt.dart';
import '../Get_all_stories/cuibt/all_stories_state.dart';
import '../home/screens/damarota_page_screens/trade_screens/trade_zone_screens/motor_zone.dart';
import '../home/screens/damarota_page_screens/trade_screens/trade_zone_screens/motor_zone/cubit/motor_zone_cubit.dart';
import '../reels/model/reels_model.dart';
import '../sub_categories/sub_category_screen.dart';
import 'model/mention_model.dart';

class MyBeepScreen extends StatelessWidget {
  const MyBeepScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    print("uId==>from my beep screen>>$uId");
    final mentionCubit = context.read<MentionCubit>()..getMentions(uId!);
    return SafeArea(
      child: BlocConsumer<MentionCubit, MentionState>(
        listener: (context, state) {
          if (state is MentionError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          if (state is MentionLoading) {
            return const Center(child: CupertinoActivityIndicator());
          } else if (state is MentionSuccess) {
            final mentions = state.mentions;

            if (mentions!.isEmpty) {
              return Center(
                child: Text(
                  'No beeps yet.',
                  style: TextStyles.font18BlackBold(context),
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () => context.read<MentionCubit>().getMentions(uId!),
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 12,
                ),
                itemCount: mentions.length,
                itemBuilder: (context, index) {
                  final mention = mentions[index];

                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: ColorsManager.moreLightGray(context),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: ColorsManager.deepGold(context),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: ColorsManager.deepGold(
                            context,
                          ).withValues(alpha: 0.5),
                          blurRadius: 5,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        // زر الحذف في الزاوية اليمنى العليا
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          leading: ReusableBorderedImage(
                            imageUrl:
                                '${ApiConstants.imageApi}${mention.ownerImage}',
                            size: 35,
                          ),
                          title: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: RichText(
                              text: TextSpan(
                                style: TextStyles.font13BlackRegular(context),
                                children: [
                                  const TextSpan(
                                    text: 'You were mentioned by ',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  TextSpan(
                                    text: mention.ownerName ?? '',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (mention.description != null &&
                                  mention.description!.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    mention.description!,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontStyle: FontStyle.italic,
                                      color: Colors.grey[700],
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              // TODO: the relative-time row ("2h ago")
                              // was removed here because `beepedAt`
                              // no longer exists on the Mention model
                              // — GetAllMyMention doesn't return a
                              // timestamp anymore. Re-add once/if
                              // backend brings that field back.
                            ],
                          ),
                          onTap: () {},
                        ),

                        // Positioned(
                        //   top: 6,
                        //   right: 6,
                        //   child: GestureDetector(
                        //     behavior: HitTestBehavior.opaque,
                        //     onTap: () {
                        //       showDialog(
                        //         context: context,
                        //         builder: (context) => AlertDialog(
                        //           title: const Text('Delete Mention'),
                        //           content: const Text(
                        //             'Are you sure you want to delete this mention?',
                        //           ),
                        //           actions: [
                        //             TextButton(
                        //               onPressed: () =>
                        //                   Navigator.of(context).pop(),
                        //               child: const Text('Cancel'),
                        //             ),
                        //             TextButton(
                        //               onPressed: () async {
                        //                 Navigator.of(context).pop();

                        //                 final cubit = context
                        //                     .read<MentionCubit>();
                        //                 await cubit.deleteMention(mention);
                        //               },
                        //               child: const Text(
                        //                 'Delete',
                        //                 style: TextStyle(color: Colors.red),
                        //               ),
                        //             ),
                        //           ],
                        //         ),
                        //       );
                        //     },
                        //     child: const Icon(
                        //       Icons.delete,
                        //       color: Colors.red,
                        //       size: 20,
                        //     ),
                        //   ),
                        // ),

                        // TODO: the green "read" checkmark was removed
                        // — `isViewed` no longer exists on the model or
                        // in the API response. Re-add once/if backend
                        // brings that field back.
                      ],
                    ),
                  );
                },
              ),
            );
          } else {
            return const Center(
              child: Text(
                'Could not load mentions.',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }
        },
      ),
    );
  }
}
