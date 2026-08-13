import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/helpers/spacing.dart';
import '../../../core/shared_constants.dart';
import '../../../core/theming/colors.dart';
import '../../../core/theming/styles.dart';
import '../../../generated/l10n.dart';
import '../data/post_type_config.dart';

class PostTypeSection extends StatelessWidget {
  final String postType;

  const PostTypeSection({
    super.key,
    required this.postType,
  });

  @override
  Widget build(BuildContext context) {
    final config = PostTypeConfig.getPostTypeConfig(postType);
    final label = config['label'] ?? '';

    // Build the breadcrumb from profile data: City · Zone · Gate
    final breadcrumb = [
      profileBusinessCity,
      profileBusinessZone,
      profileBusinessGate,
    ].where((s) => s != null && s.trim().isNotEmpty).join(' · ');

    final profileInfo = breadcrumb.isEmpty ? '—' : breadcrumb;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Line 1: Post type (Label)
          Text(
            S.of(context).postTypeLabel,
            style: TextStyles.font14BlackBold(context).copyWith(
              color: Colors.black,
            ),
          ),
          verticalSpace(4),
          // Line 2: [Label] (from your profile: ...)
          RichText(
            text: TextSpan(
              style: TextStyles.font14GrayRegular(context).copyWith(
                color: const Color(0xFF555555),
              ),
              children: [
                TextSpan(
                  text: label,
                ),
                const TextSpan(text: ' '),
                TextSpan(
                  text: S.of(context).fromYourProfile(profileInfo),
                ),
              ],
            ),
          ),
          verticalSpace(12),
          Divider(
            color: ColorsManager.lighterGray(context).withValues(alpha: 0.5),
            thickness: 1,
          ),
        ],
      ),
    );
  }
}
