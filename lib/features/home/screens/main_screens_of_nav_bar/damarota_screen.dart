import 'dart:io';

import 'package:auto_size_text/auto_size_text.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:damarota_new/core/helpers/extensitions.dart';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/core/theming/app_theme.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/core/widgets/damarota_logo.dart';
import 'package:damarota_new/core/widgets/sliver_grid_with_height.dart';
import 'package:damarota_new/features/Get_all_reels/cuibt/all_reels_cuibt.dart';
import 'package:damarota_new/features/Get_all_stories/cuibt/all_stories_cuibt.dart';
import 'package:damarota_new/features/home/cubit/app_cubit/app_cubit.dart';
import 'package:damarota_new/features/home/show_need_login_sheet.dart';
import 'package:damarota_new/features/home/widgets/become_member_dialog.dart';
import 'package:damarota_new/features/home/widgets/contact_dialog.dart';
import 'package:damarota_new/features/home/widgets/main_grid_widget.dart';
import 'package:damarota_new/features/main_category/cuibt/main_category_cuibt.dart';
import 'package:damarota_new/features/main_category/cuibt/main_category_state.dart';
import 'package:damarota_new/features/my_today_motors/cuibt/today_motor_cuibt.dart';
import 'package:damarota_new/generated/l10n.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import '../../../../core/helpers/skeleton_box.dart';
import '../../../../core/networking/api_constants.dart';
import '../../../../core/networking/api_error_handler.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/widgets/reusableborderedimage copy.dart';
import '../../../../core/widgets/reusableborderedimage.dart';
import '../../../auth/login/login_screen.dart';
import '../../../my_beep/cuibt/mention_cuibt.dart';
import '../../widgets/about_dialog.dart';
import '../../widgets/approved_dialog.dart';
import '../../widgets/settings_dialog.dart';
import '../../widgets/privacy_dialog.dart';
import '../../widgets/taplet_main_grid.dart';
import '../damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import '../damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_state.dart';
import '../damarota_page_screens/trade_screens/trade_zone_screens/motor_zone.dart';
import '../damarota_page_screens/trade_screens/trade_zone_screens/motor_zone/cubit/motor_zone_cubit.dart';

class DamarotaScreen extends StatefulWidget {
  const DamarotaScreen({super.key});

  @override
  State<DamarotaScreen> createState() => _DamarotaScreenState();
}

class _DamarotaScreenState extends State<DamarotaScreen> {
  int? _postscount = 0;
  bool _imagesCached = false;
  bool _dialogShown = false; // ✅ Track if dialog has been shown

  @override
  void initState() {
    super.initState();
    context.read<AppCubit>().loadUnreadNotificationCount();

    final categoryState = context.read<CategoryCubit>().state;
    if (categoryState is! CategoryLoaded) {
      context.read<CategoryCubit>().fetchCategories();
    }

    _fetchProfileData();
    if (uId != null) {
      context.read<MentionCubit>().getMentions(uId!);
    }

    // ✅ NEW: Show login dialog if user is not logged in and first time
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showLoginDialogIfNeeded();

      if (justRestoredGuestSession) {
        justRestoredGuestSession =
            false; // consume the flag so it only shows once
        Constants.showToast(
          msg: S.of(context).browsingAsGuest,
          gravity: ToastGravity.BOTTOM,
        );
      }
    });
  }

  // ✅ NEW: Show login dialog if user not logged in
  void _showLoginDialogIfNeeded() {
    if (!_dialogShown && uId == null && guestUserId == null) {
      _dialogShown = true;
      showNeedLoginSheet(context);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_imagesCached) {
      _imagesCached = true;

      // ✅ Pre-warm category images
      final categoryState = context.read<CategoryCubit>().state;
      if (categoryState is CategoryLoaded) {
        for (final cat in categoryState.categories) {
          precacheImage(
            CachedNetworkImageProvider("${ApiConstants.imageApi}${cat.image}"),
            context,
          );
        }
      }

      // ✅ Pre-warm profile image
      final profileState = context.read<GetProfileCubit>().state;
      if (profileState is GetProfileLoaded) {
        precacheImage(
          CachedNetworkImageProvider(
            "${ApiConstants.imageApi}${profileState.profile.imageLogo}",
          ),
          context,
        );
      }
    }
  }

  void _fetchProfileData() {
    if (uId != null) {
      context.read<GetProfileCubit>().getProfile(uId!);
    }
  }

  void _openMotorZone(int mainCategoryId, int subCategoryId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) =>
                  MotorZoneCubit(Dio())
                    ..setCategory(mainCategoryId, subCategoryId),
            ),
            BlocProvider(create: (_) => AllStoriesCubit(Dio())),
            BlocProvider(create: (_) => AllReelsCubit(Dio())),
            BlocProvider(create: (_) => TodayMotorCubit()),
          ],
          child: MotorZoneScreen(
            mainCategoryId: mainCategoryId,
            subCategoryId: subCategoryId,
          ),
        ),
      ),
    );
  }

  Widget _buildTabletBody(
    BuildContext context,
    bool isPortrait,
    bool isArabic,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          verticalSpace(6),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [DamarotaAppBarfullLogo()],
          ),
          AutoSizeText.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: S
                      .of(context)
                      .exploreBusinessCitiesInOurCommunityDamarota,
                  style: TextStyle(
                    color: ColorsManager.secondaryText(context),
                    fontWeight: FontWeight.w500,
                    fontSize: 10.sp,
                  ),
                ),
                TextSpan(
                  text:
                      " ${NumberFormat.decimalPattern('en_US').format(_postscount ?? 0)} ",
                  style: TextStyles.numbers(context).copyWith(
                    color: Color(0xFFA57E62),
                    fontWeight: FontWeight.w700,
                    fontSize: 11.sp,
                  ),
                ),
                TextSpan(
                  text: S.of(context).ad,
                  style: TextStyle(
                    color: ColorsManager.secondaryText(context),
                    fontWeight: FontWeight.w500,
                    fontSize: 10.sp,
                  ),
                ),
              ],
            ),
            maxLines: 1,
            minFontSize: 8,
            overflow: TextOverflow.ellipsis,
          ),
          verticalSpace(8),

          // 👇 ده الفرق الأساسي: Expanded بدل SizedBox بارتفاع نسبي ثابت
          Expanded(
            child: BlocBuilder<CategoryCubit, CategoryState>(
              builder: (context, state) {
                if (state is CategoryLoading) {
                  return _buildCategorySkeletons(isPortrait);
                }
                if (state is CategoryError) {
                  return Center(
                    child: Text(
                      'Error: ${ResponseMessage.NO_INTERNET_CONNECTION}',
                      style: TextStyles.font13BlackRegular(context),
                    ),
                  );
                } else if (state is CategoryLoaded) {
                  final categories = state.categories;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (!mounted) return;
                    setState(() => _postscount = state.countPosts);
                  });

                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    child: ColoredBox(
                      color: const Color(0x337A7A78),
                      // 👇 LayoutBuilder بيحسب ارتفاع كل عنصر بحيث القائمة تملأ المساحة بالكامل
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          const spacing = 5.0;
                          final totalSpacing =
                              spacing *
                              (categories.length - 1).clamp(
                                0,
                                categories.length,
                              );
                          final itemHeight = categories.isEmpty
                              ? 35.h
                              : (constraints.maxHeight - totalSpacing) /
                                    categories.length;

                          return GridView.builder(
                            shrinkWrap: false,
                            padding: EdgeInsets.zero,
                            physics: const AlwaysScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCountAndFixedHeight(
                                  crossAxisCount: 1,
                                  crossAxisSpacing: 10.w,
                                  mainAxisSpacing: spacing,
                                  height: itemHeight,
                                ),
                            itemCount: categories.length,
                            itemBuilder: (_, index) {
                              final category = categories[index];
                              final categoryTitle =
                                  isArabic &&
                                      (category.arabicName != null &&
                                          category.arabicName!.isNotEmpty)
                                  ? category.arabicName!
                                  : category.name;
                              return TapletMainGrid(
                                index: index,
                                title: categoryTitle,
                                icons: category.image,
                                screens: category.id.toString(),
                                count: category.count == 0 ? '' : '',
                                onTap: () => _handleCategoryTap(
                                  context,
                                  category,
                                  index,
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  );
                }
                return const SizedBox();
              },
            ),
          ),

          verticalSpace(4),
          _buildUserRow(context, isDark),
          verticalSpace(4),
          _buildBottomLinks(context),
          verticalSpace(10),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isPortrait = mediaQuery.orientation == Orientation.portrait;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final AppCubit cubit = AppCubit.get(context);

    return SafeArea(
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: context.isTablet
            ? _buildTabletBody(context, isPortrait, isArabic)
            : SingleChildScrollView(
                // ⬅️ كود الموبايل الأصلي بدون أي تغيير
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      verticalSpace(6),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [DamarotaAppBarfullLogo()],
                      ),
                      AutoSizeText.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: S
                                  .of(context)
                                  .exploreBusinessCitiesInOurCommunityDamarota,
                              style: TextStyle(
                                color: ColorsManager.secondaryText(context),
                                fontWeight: FontWeight.w500,
                                fontSize: 10.sp,
                              ),
                            ),
                            TextSpan(
                              text:
                                  " ${NumberFormat.decimalPattern('en_US').format(_postscount ?? 0)} ",
                              style: TextStyles.numbers(context).copyWith(
                                color: Color(0xFFA57E62),
                                fontWeight: FontWeight.w700,
                                fontSize: 11.sp,
                              ),
                            ),
                            TextSpan(
                              text: S.of(context).ad,
                              style: TextStyle(
                                color: ColorsManager.secondaryText(context),
                                fontWeight: FontWeight.w500,
                                fontSize: 10.sp,
                              ),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        minFontSize: 8,
                        overflow: TextOverflow.ellipsis,
                      ),
                      verticalSpace(8),
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.63,
                        child: BlocBuilder<CategoryCubit, CategoryState>(
                          builder: (context, state) {
                            if (state is CategoryLoading) {
                              return _buildCategorySkeletons(isPortrait);
                            }
                            if (state is CategoryError) {
                              return Center(
                                child: Text(
                                  'Error: ${ResponseMessage.NO_INTERNET_CONNECTION}',
                                  style: TextStyles.font13BlackRegular(context),
                                ),
                              );
                            } else if (state is CategoryLoaded) {
                              final categories = state.categories;
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (!mounted) return;
                                setState(() => _postscount = state.countPosts);
                              });
                              return Padding(
                                padding: EdgeInsets.symmetric(horizontal: 4.w),
                                child: ColoredBox(
                                  color: const Color(0x337A7A78),
                                  child: GridView.builder(
                                    shrinkWrap: false,
                                    padding: EdgeInsets.zero,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCountAndFixedHeight(
                                          crossAxisCount: 1,
                                          crossAxisSpacing: 10.w,
                                          mainAxisSpacing: 5.h,
                                          height: isPortrait ? 35.h : 75.h,
                                        ),
                                    itemCount: categories.length,
                                    itemBuilder: (_, index) {
                                      final category = categories[index];
                                      final categoryTitle =
                                          isArabic &&
                                              (category.arabicName != null &&
                                                  category
                                                      .arabicName!
                                                      .isNotEmpty)
                                          ? category.arabicName!
                                          : category.name;
                                      return MainGridItems(
                                        index: index,
                                        title: categoryTitle,
                                        icons: category.image,
                                        screens: category.id.toString(),
                                        count: category.count == 0 ? '' : '',
                                        onTap: () => _handleCategoryTap(
                                          context,
                                          category,
                                          index,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              );
                            }
                            return const SizedBox();
                          },
                        ),
                      ),
                      verticalSpace(4),
                      _buildUserRow(context, isDark),
                      verticalSpace(4),
                      _buildBottomLinks(context),
                      verticalSpace(10),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  // ── Skeleton placeholder for the category grid ───────────────
  Widget _buildCategorySkeletons(bool isPortrait) {
    const int skeletonCount = 7;
    final double itemHeight = isPortrait ? 35.h : 75.h;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: skeletonCount,
        separatorBuilder: (_, __) => SizedBox(height: 5.h),
        itemBuilder: (_, __) => SkeletonBox(
          width: double.infinity,
          height: itemHeight,
          borderRadius: 7,
        ),
      ),
    );
  }

  // ── handler الأقسام ───────────────────────────────────────
  void _handleCategoryTap(BuildContext context, dynamic category, int index) {
    if (Platform.isIOS && index > 1) {
      Constants.showErrorDialog(context: context, msg: S.of(context).soon);
      return;
    }
    if (category.isHide) {
      if (uId == null && guestUserId == null) {
        showNeedLoginSheet(context);
      } else {
        Constants.showErrorDialog(
          context: context,
          msg: S.of(context).thisCategoryWillBeAvailableSoon,
        );
      }
      return;
    }
    if (category.id == 1) {
      if (uId == null && guestUserId == null) {
        showNeedLoginSheet(context);
      } else {
        _openMotorZone(category.id, 1);
      }
    }
    if (category.id == 2) {
      if (uId == null && guestUserId == null) {
        showNeedLoginSheet(context);
      } else {
        _openMotorZone(category.id, 16);
      }
    }
    if (category.id == 10) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).thisCategoryWillBeAvailableSoon,
      );
    }
  }

  // ── صف المستخدم ───────────────────────────────────────────
  Widget _buildUserRow(BuildContext context, bool isDark) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // زر Logout أو Become Member
          if (uId == null)
            _buildActionButton(
              context,
              imageUrl: "assets/images/Regester.png",
              label: S.of(context).becomeAMember,
              onTap: () => showBecomeAMemberDialog(context),
              size: 32,
            )
          else
            _buildActionButton(
              context,
              imageUrl: "assets/images/logout.png",
              label: S.of(context).logout,
              onTap: () => Constants.showConfirmDialog(
                context: context,
                title: S.of(context).logout,
                content: S.of(context).areYouSureYouWantToLogout,
                onConfirm: () {
                  Constants.signOut(context);
                  Navigator.pop(context);
                },
              ),
            ),

          const SizedBox(width: 16),

          // زر Login أو Profile
          if (uId == null)
            _buildActionButton(
              context,
              imageUrl: "assets/images/Login.png",
              label: S.of(context).loginAMember,
              withoutBorder: true,
              onTap: () => showDialog(
                context: context,
                // ✅ barrierColor شفاف افتراضي على التابلت والموبايل بالظبط زي بعض
                builder: (_) => Dialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  surfaceTintColor: Theme.of(context).scaffoldBackgroundColor,
                  elevation: 5,
                  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                  child: SizedBox(
                    // ✅ عرض ثابت أوضح على التابلت بدل .w اللي بيكبر مع عرض الشاشة
                    width: context.isTablet ? 380 : 300.w,
                    child: const SingleChildScrollView(
                      child: Column(children: [LoginScreen()]),
                    ),
                  ),
                ),
              ),
            )
          else
            BlocConsumer<GetProfileCubit, GetProfileState>(
              listener: (context, state) {
                if (state is GetProfileLoaded) {
                  if (state.profile.emailConfirmed == false) {
                    context.pushReplacementNamed(
                      Routes.ConfirmationWaitingScreen,
                    );
                  }
                }
              },
              builder: (context, state) {
                if (state is GetProfileLoading) {
                  // ── SKELETON: profile row while loading ──
                  return Row(
                    children: [
                      const SkeletonCircle(size: 35),
                      horizontalSpace(6),
                      SkeletonBox(width: 90.w, height: 14.h, borderRadius: 6),
                    ],
                  );
                } else if (state is GetProfileLoaded) {
                  final profile = state.profile;
                  return InkWell(
                    onTap: () {
                      roles == 'User'
                          ? context.pushNamed(Routes.profileFollowerScreen)
                          : context.pushNamed(Routes.profileScreen);
                    },
                    child: Row(
                      children: [
                        ReusableBorderedImage(
                          imageUrl:
                              "${ApiConstants.imageApi}${profile.imageLogo}",
                          size: 35,
                        ),
                        horizontalSpace(6),
                        Text(
                          '${profile.firstName} ${profile.lastName ?? ""}',
                          style: TextStyles.font13BlackBold(context),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  );
                }
                return CupertinoActivityIndicator(
                  color: ColorsManager.mainBlue(context),
                );
              },
            ),
        ],
      ),
    );
  }

  // ── Action Button مساعد ───────────────────────────────────
  Widget _buildActionButton(
    BuildContext context, {
    required String imageUrl,
    required String label,
    required VoidCallback onTap,
    double? size,
    bool withoutBorder = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 2.w),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ReusableBorderedImageCopy(
              imageUrl: imageUrl,
              size: size ?? 24,
              withoutborder: withoutBorder,
            ),
            horizontalSpace(6),
            Text(
              label,
              style: TextStyles.font13BlackBold(context),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  // ── روابط الأسفل ─────────────────────────────────────────
  Widget _buildBottomLinks(BuildContext context) {
    final linkStyle = TextStyle(
      fontSize: 11.sp,
      fontWeight: FontWeight.w500,
      color: ColorsManager.secondaryText(context),
    );

    final links = [
      (S.of(context).approved, () => approvedDialog(context)),
      (S.of(context).about, () => aboutDialog(context)),
      (S.of(context).settings, () => settingsDialog()),
      (S.of(context).privacy, () => privacyDialog(context)),
      (S.of(context).contact, () => contactDialog(context)),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: links.map((item) {
          final isLast = item == links.last;
          return Row(
            children: [
              InkWell(
                onTap: item.$2,
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 2.w),
                  child: Text(item.$1, style: linkStyle),
                ),
              ),
              if (!isLast) ...[
                horizontalSpace(6),
                Text(
                  '·',
                  style: TextStyle(
                    color: ColorsManager.gray(context),
                    fontSize: 14.sp,
                  ),
                ),
                horizontalSpace(6),
              ],
            ],
          );
        }).toList(),
      ),
    );
  }
}
