import 'package:damarota_new/core/theming/colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/shared_constants.dart';
import '../../../../core/widgets/dialog_widget_item.dart';
import '../../../../core/widgets/dialog_widget_regitems.dart';
import '../../../../generated/l10n.dart';
import '../../../home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import '../../../posts/cuibt/post_cuibt.dart';
import '../../../sold_posts/sold_cuibt.dart';

Widget SoldAlert(BuildContext context, int postId) {
  return BlocBuilder<AddPostOnSoldCubit, AddPostOnSoldStates>(
    builder: (context, state) {
      return DialogWidgetRegitems(
        title: S.of(context).postAlertSoldDeletePost,
        titleColor: Theme.of(context).textTheme.bodyLarge!.color,
        description: S.of(context).postAlertSoldActionWillDelete,
        icon: Image.asset(
          'assets/images/sold2.png',
          width: 26,
          height: 26,
          color: ColorsManager.deepGold(context),
        ),
        onPressed: () {
          final soldCubit = context.read<AddPostOnSoldCubit>();
          final postCubit = context.read<PostCubit>();

          soldCubit.addPostToSold(postId);
          postCubit.removePostById(postId);

          // لا تغلق النافذة هنا، ستغلق تلقائياً من PostScreen عند النجاح
        },
      );
    },
  );
}

// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import '../../../../core/shared_constants.dart';
// import '../../../../core/widgets/dialog_widget_item.dart';
// import '../../../home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
// import '../../../posts/cuibt/post_cuibt.dart';
// import '../../../sold_posts/sold_cuibt.dart';
//
// Widget SoldAlert(int postId) {
//   return BlocBuilder<AddPostOnSoldCubit, AddPostOnSoldStates>(
//     builder: (context, state) {
//       return DialogWidgetItem(
//         title: 'Sold',
//         description: 'If your car is sold finally?',
//         icon: Icons.done_outline,
//         onPressed: () {
//           final soldCubit = context.read<AddPostOnSoldCubit>();
//           final postCubit = context.read<PostCubit>();
//
//           soldCubit.addPostToSold(postId);
//           postCubit.removePostById(postId);
//
//           // لا تغلق النافذة هنا، ستغلق تلقائياً من PostScreen عند النجاح
//         },
//       );
//     },
//   );
// }
//
