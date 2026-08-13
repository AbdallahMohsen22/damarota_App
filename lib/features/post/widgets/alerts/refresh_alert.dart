import 'package:damarota_new/features/posts/cuibt/post_state.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../core/helpers/refresh_manager.dart';
import '../../../../core/shared_constants.dart';
import '../../../../core/theming/colors.dart';
import '../../../../core/widgets/dialog_widget_item.dart';
import '../../../../core/widgets/dialog_widget_regitems.dart';
import '../../../../generated/l10n.dart';
import '../../../posts/cuibt/post_cuibt.dart';
import '../../../posts/helpers/post_error_translator.dart';

Widget RefreshAlert({required BuildContext context, required int postId}) {
  return BlocProvider(
    create: (context) => PostCubit(Dio()),
    child: BlocConsumer<PostCubit, PostState>(
      listener: (context, state) {
        if (state is RefreshSuccess) {
          Navigator.pop(context);
          Constants.showToast(msg: state.msg);
        }
        if (state is RefreshFailed && state.code != null) {
          Constants.showToast(
            msg: PostErrorTranslator.translate(context, state.code!),
          );
        }
      },
      builder: (context, state) {
        return FutureBuilder<bool>(
          future: RefreshManager.canRefresh(postId),
          builder: (context, snapshot) {
            final canRefresh = snapshot.data ?? true;
            final isRefreshing = state is RefreshLoading;

            return DialogWidgetRegitems(
              title: S.of(context).postAlertRefresh,
              titleColor: Theme.of(context).textTheme.bodyLarge!.color,
              description: canRefresh
                  ? S.of(context).postAlertRefreshYourPost
                  : S.of(context).postAlertRefreshOnce24Hours,
              // icon: FontAwesomeIcons.arrowsRotate,
              icon: Image.asset(
                'assets/images/refresh.png',
                width: 24,
                height: 24,
                color: ColorsManager.deepGold(context),
              ),
              onPressed: canRefresh && !isRefreshing
                  ? () => context.read<PostCubit>().Refreshpost(postId: postId)
                  : null,
              isLoading: isRefreshing,
            );
          },
        );
      },
    ),
  );
}
