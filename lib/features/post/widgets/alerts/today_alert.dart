import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../../../core/shared_constants.dart';
import '../../../../core/widgets/dialog_widget_item.dart';
import '../../../my_today_motors/cuibt/today_motor_cuibt.dart';

Widget ToDayAlert(BuildContext context, int postId) {
  return BlocConsumer<AddTodayMotorCubit, AddTodayMotorStates>(
    listener: (context, state) {
      if (state is AddTodayMotorSuccess) {
        Constants.showToast(
          msg: 'Post added to today motor successfully!',
          gravity: ToastGravity.BOTTOM,
          color: Colors.green,
        );
        Navigator.pop(context);
      } else if (state is AddTodayMotorError) {
        print("Error==>>>${state.error}");
        Constants.showToast(
          msg: "Failed to add this post to today motor",
          gravity: ToastGravity.BOTTOM,
          color: Colors.red,
        );
      }
    },
    builder: (context, state) {
      final cubit = AddTodayMotorCubit.get(context);
      return DialogWidgetItem(
        title: 'Add Turbo',
        description: 'You can add this post as Turbo',
        icon: Icons.shopping_bag,
        onPressed: () {
          cubit.addPostToToday(postId: postId, userId: uId!);
        },
      );
    },
  );
}
