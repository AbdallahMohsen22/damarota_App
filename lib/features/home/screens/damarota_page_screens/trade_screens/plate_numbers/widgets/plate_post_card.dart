// ignore_for_file: must_be_immutable
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/features/post/model/plate_model.dart';
import 'package:damarota_new/features/post/model/post_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:damarota_new/generated/l10n.dart';

import '../../../../../../post/widgets/post_header.dart';
import 'plate_post_icons.dart';

/// Card for a single plate post – same visual style as [PostView].
class PlatePostCard extends StatelessWidget {
  const PlatePostCard({super.key, required this.post});

  final PlatePost post;

  @override
  Widget build(BuildContext context) {
    final plate = post.post!;
    final user = post.user;
    final images = plate.images ?? [];
    final postInfo = Post_info(
      id: plate.id,
      images: images,
      carMake: 'Car Make',
      carModel: 'Car Model',
      carTrim: 'Car Trim',
      modelYear: 2020,
      fuel: 'Fuel',
      transmission: 'Transmission',
      driveSystem: 'Drive System',
      litters: 'Litters',
      cylinder: 'Cylinder',
      engineAspirated: 'Engine Aspirated',
      carmakeOrigin: 'Car Make Origin',
      regionalSpecs: 'Regional Specs',
      bodyCategory: 'Body Category',
      steeringSide: 'Steering Side',
      doors: 'Doors',
      specsTrim: 'Specs Trim',
      seats: 'Seats',
      sunRoof: 'Sun Roof',
      conversionBody: 'Conversion Body',
      mobile: 'Mobile',
      whatsapp: 'Whatsapp',
      location: 'Location',
      report: '',
      sold: false,
      feature: false,
      refresh: false,
      businessGate: 'Business',
      conditionMotor: 'Condition Motor',
      isExport: false,
      exportTo: [],
      damage: null,
      usedAndNew: null,
      auctionUsed: null,
      mainCategoryId: 1,
      subCategoryId: 1,
      priceForExport: 0,
      isRent: false,
      rentType: [],
      isDamage: false,
    );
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
              //bottom: BorderSide(color: ColorsManager.gray(context)),
              left: BorderSide.none,
              right: BorderSide.none,
            ),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 0),
                child: Container(
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 5.h,
                      vertical: 3.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(10.r),
                        bottomRight: Radius.circular(10.r),
                      ),
                      border: Border(
                        bottom: BorderSide(color: ColorsManager.gray(context)),
                        //bottom: BorderSide(color: ColorsManager.gray(context)),
                        left: BorderSide.none,
                        right: BorderSide.none,
                      ),
                    ),
                    child: PostHeader(
                      post: Post(post: postInfo, user: user),
                      isProfile: false,
                      isTurbo: false,
                    ),
                  ),
                ),
              ),
              verticalSpace(3.h),
              // Plate details (title row – like CarDetails)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (plate.plateCategory != null)
                          Text(
                            '${plate.plateCategory}',
                            style: TextStyles.font18BlackBold(context),
                          ),
                        horizontalSpace(6),
                        if (plate.plateCity != null)
                          Text(
                            plate.plateCity!,
                            style: TextStyles.font13BlackBold(context),
                          ),
                        if (plate.plateCode != null) ...[
                          horizontalSpace(4),
                          Text(
                            ' • ${plate.plateCode} ${plate.plateNumber ?? ''}',
                            style: TextStyles.font13BlackBold(context),
                          ),
                        ],
                      ],
                    ),
                    verticalSpace(4.h),
                  ],
                ),
              ),
              Image.asset(
                'assets/plate_bg.png',
                width: double.infinity,
                height: 200.h,
                fit: BoxFit.cover,
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                child: Row(
                  children: [
                    if (plate.isPriceAskUs == true)
                      Text(
                        S.of(context).askUs,
                        style: TextStyles.font18BlackBold(context),
                      )
                    else if (plate.sellingPrice != null)
                      Text(
                        '${plate.sellingPrice!.toStringAsFixed(0)} ${S.of(context).aed}',
                        style: TextStyles.font18BlackBold(context),
                      ),
                    const Spacer(),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: ColorsManager.gray(context).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Text(
                        plate.priceNegotiation == true
                            ? S.of(context).negotiation
                            : S.of(context).notNegotiation,
                        style: TextStyles.font10BlackBold(context),
                      ),
                    ),
                  ],
                ),
              ),
              verticalSpace(3.h),
              // Icons row (plate-specific API: like, save, share, call, beep, WhatsApp)
              PlatePostIcons(platePost: post),
            ],
          ),
        ),
      ),
    );
  }
}
