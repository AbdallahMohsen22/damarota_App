import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/shared_constants.dart' show Constants;
import '../../../../core/theming/colors.dart';
import '../../../../core/widgets/dialog_widget_item.dart';
import '../../../../core/widgets/dialog_widget_regitems.dart';
import '../../../sold_posts/sold_cuibt.dart';

Widget returnFromSoldAlert(int postId) {
  return BlocBuilder<AddPostOnSoldCubit, AddPostOnSoldStates>(
    builder: (context, state) {
      final isLoading = state is RemovePostFromSoldLoading;
      return DialogWidgetRegitems(
        title: 'Return from Sold',
        description: 'Re-activate this post?',
        icon: Image.asset(
          'assets/images/sold2.png',
          width: 26,
          height: 26,
          color: ColorsManager.deepGold(context),
        ),
        isLoading: isLoading,
        onPressed: isLoading
            ? null
            : () {
                final soldCubit = context.read<AddPostOnSoldCubit>();
                soldCubit.removePostFromSold(postId);
                Navigator.of(context).pop();
              },
      );
    },
  );
}
