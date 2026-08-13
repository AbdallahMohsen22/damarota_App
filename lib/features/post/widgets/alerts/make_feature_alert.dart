import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/helpers/refresh_manager.dart';
import '../../../../core/shared_constants.dart';
import '../../../../core/theming/styles.dart';
import '../../../../generated/l10n.dart';
import '../../../posts/cuibt/post_cuibt.dart';
import '../../../posts/cuibt/post_state.dart';
import '../../../posts/helpers/post_error_translator.dart';

void showFeatureDialog({required BuildContext context, required int postId}) {
  showDialog(
    context: context,
    builder: (context) {
      return BlocProvider(
        create: (context) => PostCubit(Dio()),
        child: BlocConsumer<PostCubit, PostState>(
          listener: (context, state) {
            if (state is FeatureSuccess) {
              Navigator.pop(context);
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
                return Dialog(
                  // ✅ FIX: Theme-aware dialog background
                  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.0),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              S.of(context).featurePostTitle,
                              style: TextStyles.font18BlackBold(context),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.close,
                                // ✅ FIX: Theme-aware icon color
                                color: Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? Colors.white
                                    : Colors.black,
                              ),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Text(
                          canFeature
                              ? S.of(context).featureThisPost24Hours
                              : S.of(context).featureOnce24Hours,
                          style: TextStyles.font14DarkBlueMedium(context),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            // ✅ FIX: Theme-aware button colors
                            backgroundColor:
                                Theme.of(context).colorScheme.primary,
                            foregroundColor:
                                Theme.of(context).brightness == Brightness.dark
                                    ? Colors.black
                                    : Colors.white,
                          ),
                          onPressed: canFeature && !isFeaturing
                              ? () => context
                                  .read<PostCubit>()
                                  .MakeFeature(postId: postId)
                              : null,
                          child: isFeaturing
                              ? const CircularProgressIndicator(
                                  color: Colors.white)
                              : Text(S.of(context).confirmFeature),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      );
    },
  );
}