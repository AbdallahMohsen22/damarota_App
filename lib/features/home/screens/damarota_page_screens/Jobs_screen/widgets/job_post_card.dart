import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/core/widgets/reusableborderedimage.dart';
import 'package:damarota_new/features/post_plate_jobs_form/jobs/job_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Card for a single job post.
class JobPostCard extends StatelessWidget {
  const JobPostCard({super.key, required this.job});

  final JobPost job;

  @override
  Widget build(BuildContext context) {
    final info = job.post!;
    final user = job.user;

    return Container(
      color: ColorsManager.lightGray(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3.0),
        child: Container(
          width: MediaQuery.sizeOf(context).width,
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(10.r),
              topRight: Radius.circular(10.r),
            ),
            border: Border(
              top: BorderSide(color: ColorsManager.gray(context)),
              left: BorderSide.none,
              right: BorderSide.none,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User header
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
                child: Row(
                  children: [
                    ReusableBorderedImage(
                      imageUrl: '${ApiConstants.imageApi}${user?.imageLogo ?? ''}',
                      size: 40,
                    ),
                    horizontalSpace(8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${user?.firstName ?? ''} ${user?.lastName ?? ''}'.trim(),
                            style: TextStyles.font14BlackBold(context),
                          ),
                          if (user?.businessCity != null && user!.businessCity!.isNotEmpty)
                            Text(
                              user.businessCity!,
                              style: TextStyles.font12GrayRegular(context),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: ColorsManager.gray(context)),
              // Job content
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (info.jobTitle != null && info.jobTitle!.isNotEmpty)
                      Text(
                        info.jobTitle!,
                        style: TextStyles.font18BlackBold(context),
                      ),
                    verticalSpace(6.h),
                    if (info.description != null && info.description!.isNotEmpty)
                      Text(
                        info.description!,
                        style: TextStyles.font13GrayRegular(context),
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                      ),
                    verticalSpace(8.h),
                    Row(
                      children: [
                        if (info.salary != null)
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                            decoration: BoxDecoration(
                              color: ColorsManager.gray(context).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Text(
                              info.salary is int
                                  ? '${info.salary} AED'
                                  : '${(info.salary as double).toStringAsFixed(0)} AED',
                              style: TextStyles.font14BlackBold(context),
                            ),
                          ),
                        if (info.sold == true) ...[
                          horizontalSpace(8),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Text(
                              'Closed',
                              style: TextStyles.font12BlackBold(context),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
