import 'package:damarota_new/core/theming/colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

Widget ConditionBuilder({Widget? ifTrue, required Widget ifFalse,required bool condition,required BuildContext context}) {

  return condition
      ? Center(
        child: ifTrue ??
             CupertinoActivityIndicator(
              color: ColorsManager.mainBlue(context),
            ),
      )
      : ifFalse;
}
