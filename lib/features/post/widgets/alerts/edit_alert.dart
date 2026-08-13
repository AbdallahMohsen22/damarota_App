import 'package:damarota_new/features/post/model/post_model.dart';
import 'package:flutter/material.dart';

import '../../../../core/theming/colors.dart';
import '../../../../core/widgets/dialog_widget_regitems.dart';
import '../../../../generated/l10n.dart';
import '../../../post_plate_jobs_form/edit/edit_post_screen.dart';

Widget EditDialog(BuildContext context, int postId, Post? postModel) {
  return DialogWidgetRegitems(
      title: S.of(context).postAlertEdit,
      description: S.of(context).postAlertEditYourPost,
      titleColor: Theme.of(context).textTheme.bodyLarge!.color,
      icon: Image.asset(
        'assets/images/edite.png',
        width: 27,
        height: 27,
        color: ColorsManager.deepGold(context),
      ),
      onPressed: () {
        if (postModel?.post == null) return;
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) {
              return EditPostScreenNew(
                postId: postId,
                post: postModel,
              );
            },
          ),
        );
      });
}
