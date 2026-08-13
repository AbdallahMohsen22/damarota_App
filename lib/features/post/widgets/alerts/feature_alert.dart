import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../../core/shared_constants.dart';
import '../../../../core/theming/colors.dart';
import '../../../../core/widgets/dialog_widget_item.dart';
import '../../../../core/widgets/dialog_widget_regitems.dart';
import '../../../posts/cuibt/post_state.dart';
import 'package:damarota_new/features/posts/cuibt/post_cuibt.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/helpers/refresh_manager.dart';
import '../../../../generated/l10n.dart';
import '../../../posts/helpers/post_error_translator.dart';

Widget FeatureAlert({
  required BuildContext context,
  required bool isFeatured,
  required int postId,
}) {
  return BlocProvider(
    create: (context) => PostCubit(Dio()),
    child: BlocConsumer<PostCubit, PostState>(
      listener: (context, state) {
        if (state is FeatureSuccess) {
          Constants.showToast(msg: state.msg);
        }
        if (state is FeatureFailed && state.code != null) {
          Constants.showToast(
            msg: PostErrorTranslator.translate(context, state.code!),
          );
        }
      },
      builder: (context, state) {
        return FutureBuilder<bool>(
          future: RefreshManager.canRefresh(postId, prefix: 'feature_'),
          builder: (context, snapshot) {
            final canFeature = snapshot.data ?? true;
            final isFeaturing = state is FeatureLoading;
            return DialogWidgetRegitems(
              title: S.of(context).postAlertFeature,
              size: 30,
              // ✅ FIX: Theme-aware title color
              titleColor:
                  Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black,
              description: isFeatured
                  ? S.of(context).postAlertPostAlreadyFeatured
                  : canFeature
                  ? S.of(context).postAlertFeatureYourPost
                  : S.of(context).postAlertFeatureOnce24Hours,
              icon: Image.asset(
                'assets/images/feature_post.png',
                width: 50,
                height: 50,
                color: ColorsManager.deepGold(context),
              ),
              onPressed: !isFeatured && canFeature && !isFeaturing
                  ? () => context.read<PostCubit>().MakeFeature(postId: postId)
                  : null,
              isLoading: isFeaturing,
            );
          },
        );
      },
    ),
  );
}
