// import 'package:auto_size_text/auto_size_text.dart';
// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:carousel_slider_plus/carousel_slider_plus.dart';
// import 'package:damarota_new/core/routing/routes.dart';
// import 'package:damarota_new/features/post/widgets/post_header.dart';
// import 'package:dio/dio.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import 'package:intl/intl.dart';

// import '../../../../../../core/helpers/spacing.dart';
// import '../../../../../../injection.dart';
// import '../../../../../../core/networking/api_constants.dart';
// import '../../../../../../core/networking/api_service.dart';
// import '../../../../../../core/shared_constants.dart';
// import '../../../../../../core/theming/colors.dart';
// import '../../../../../../core/theming/styles.dart';
// import '../../../../../../core/widgets/damarota_logo.dart';
// import '../../../../../../core/widgets/dialog_widget_item.dart';
// import '../../../../../../core/widgets/reusableborderedimage.dart';
// import '../../../../../../generated/l10n.dart';
// import '../../../../../post/cubit/post_thumbnail_cubit.dart';
// import '../../../../../post/model/post_model.dart';
// import '../../../../../post/post_view.dart';
// import '../../../../../post/widgets/alerts/parent_alert.dart';
// import '../../../../../post/widgets/car_detailes.dart';
// import '../../../../../post/widgets/money_details/acction_used.dart';
// import '../../../../../post/widgets/money_details/rental_price.dart';
// import '../../../../../post/widgets/money_details/sell_damage.dart';
// import '../../../../../post/widgets/money_details/sell_new_used.dart';
// import '../../../../../post/widgets/post_icons.dart';
// import '../../../../../post/widgets/post_images.dart';
// import '../../../../../sub_categories/sub_category_screen.dart';

// class PreviewPostScreenCopy extends StatefulWidget {
//   final Post? post;
//   final int? postId;
//   final String? userId;

//   const PreviewPostScreenCopy({Key? key, this.post, this.postId, this.userId})
//     : assert(
//         post != null || postId != null,
//         'Either post or postId must be provided',
//       ),
//       super(key: key);

//   @override
//   State<PreviewPostScreenCopy> createState() => _PreviewPostScreenCopyState();
// }

// class _PreviewPostScreenCopyState extends State<PreviewPostScreenCopy> {
//   Post? _loadedPost;
//   bool _isLoading = false;

//   /// ✅ FIX: بدل ما نخزن رسالة الاستثناء الخام (e.toString())، نخزن نوع
//   /// الخطأ فقط عشان نقدر نعرض رسالة مترجمة ومناسبة للمستخدم، مع طباعة
//   /// التفاصيل الكاملة في الـ console للـ debugging.
//   bool _hasError = false;
//   bool _isServerError = false; // true لو 5xx
//   String? _debugError;

//   bool showGridView = false;
//   Post? get _effectivePost => widget.post ?? _loadedPost;

//   @override
//   void initState() {
//     super.initState();
//     if (widget.post == null && widget.postId != null) {
//       _fetchPost();
//     }
//   }

//   Future<void> _fetchPost() async {
//     if (widget.postId == null) return;
//     setState(() {
//       _isLoading = true;
//       _hasError = false;
//       _isServerError = false;
//       _debugError = null;
//     });
//     try {
//       final api = getIt<ApiService>();
//       final listPost = await api.getOnePost(
//         widget.postId!,
//         widget.userId ?? uId ?? '',
//       );

//       // Debug logging focused only on isVerified to avoid toJson casting issues
//       if (listPost.result != null && listPost.result!.isNotEmpty) {
//         final firstPost = listPost.result!.first;
//         print(
//           '🔵 getOnePost -> firstPost.isVerified = ${firstPost.isVerified}',
//         );
//       } else {
//         print('🔵 getOnePost: result list is empty');
//       }

//       final post = listPost.result != null && listPost.result!.isNotEmpty
//           ? listPost.result!.first
//           : null;
//       if (mounted) {
//         setState(() {
//           _loadedPost = post;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       // ✅ الطباعة الكاملة تفضل في الـ console بس، مش بتوصل للمستخدم
//       print('❌ [PreviewPostScreenCopy] getOnePost failed: $e');
//       final isServer =
//           e is DioException &&
//           e.response?.statusCode != null &&
//           e.response!.statusCode! >= 500;
//       if (mounted) {
//         setState(() {
//           _hasError = true;
//           _isServerError = isServer;
//           _debugError = e.toString();
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final post = _effectivePost;
//     if (post == null) {
//       if (_isLoading) {
//         return Scaffold(
//           appBar: AppBar(
//             title: const DamarotaAppBarLogo(),
//             leading: IconButton(
//               icon: const Icon(Icons.arrow_back_ios_new),
//               onPressed: () => Navigator.pop(context),
//             ),
//           ),
//           body: Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 const CircularProgressIndicator(),
//                 SizedBox(height: 16.h),
//                 Text(S.of(context).loadingDots),
//               ],
//             ),
//           ),
//         );
//       }
//       if (_hasError) {
//         return Scaffold(
//           appBar: AppBar(
//             title: const DamarotaAppBarLogo(),
//             leading: IconButton(
//               icon: const Icon(Icons.arrow_back_ios_new),
//               onPressed: () => Navigator.pop(context),
//             ),
//           ),
//           body: Center(
//             child: Padding(
//               padding: EdgeInsets.symmetric(horizontal: 24.w),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(
//                     Icons.error_outline_rounded,
//                     size: 56.sp,
//                     color: ColorsManager.gray(context),
//                   ),
//                   SizedBox(height: 16.h),
//                   Text(
//                     // ✅ رسالة مترجمة عامة بدل نص الاستثناء الخام
//                     _isServerError
//                         ? S.of(context).serverErrorTryAgain
//                         : S.of(context).failedToLoadPost,
//                     style: TextStyles.font16BlackBold(context),
//                     textAlign: TextAlign.center,
//                   ),
//                   SizedBox(height: 24.h),
//                   ElevatedButton(
//                     onPressed: _fetchPost,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: ColorsManager.deepGold(context),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(10.r),
//                       ),
//                       padding: EdgeInsets.symmetric(
//                         horizontal: 24.w,
//                         vertical: 12.h,
//                       ),
//                     ),
//                     child: Text(
//                       S.of(context).tryAgain,
//                       style: TextStyles.font14WhiteBold(context),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       }
//       return const SizedBox.shrink();
//     }

//     final user = post.user;
//     final post2 = post.post;
//     String millageMill = (post2?.millageMill?.round() ?? 0) == 0
//         ? 'Zero'
//         : NumberFormat.decimalPattern().format(
//             post2?.millageMill?.round() ?? 0,
//           );
//     bool isDamage = post2?.isDamage ?? false;
//     bool isAuctionUsed =
//         post2?.businessGate == "Auction" && post2?.conditionMotor == "Used";
//     bool isrent = profileBusinessCity == "Rental";
//     print("isAuctionUsed: ${isAuctionUsed}");
//     print("isDamage: ${isDamage}");
//     print("imageLogo: ${uId}");
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Theme.of(context).scaffoldBackgroundColor,
//         centerTitle: false,
//         titleSpacing: -5.w,
//         automaticallyImplyLeading: false,
//         leadingWidth: 30.w,
//         title: const DamarotaAppBarLogo(),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios_new),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       body: SingleChildScrollView(
//         child: Stack(
//           children: [
//             Container(
//               padding: EdgeInsets.symmetric(vertical: 1.h),
//               width: MediaQuery.sizeOf(context).width,
//               decoration: BoxDecoration(
//                 color: Theme.of(context).scaffoldBackgroundColor,
//                 borderRadius: BorderRadius.circular(0.r),
//                 border: Border(
//                   top: BorderSide(color: ColorsManager.gray(context)),
//                   bottom: BorderSide(color: ColorsManager.gray(context)),
//                   left: BorderSide.none,
//                   right: BorderSide.none,
//                 ),
//               ),
//               child: Column(
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Expanded(
//                         child: Row(
//                           children: [
//                             GestureDetector(
//                               onTap: () {
//                                 if (uId != post.user?.id) {
//                                   Navigator.pushNamed(
//                                     context,
//                                     Routes.visitedProfileScreen,
//                                     arguments: {
//                                       'visitorId': uId!,
//                                       'profileUserId': post.user!.id,
//                                       'profileusername': post.user!.userName,
//                                     },
//                                   );
//                                 } else {
//                                   Constants.showToast(
//                                     msg:
//                                         "you can manage your profile from the settings",
//                                   );
//                                 }
//                               },
//                               child: ReusableBorderedImage(
//                                 imageUrl:
//                                     '${ApiConstants.imageApi}${post.user!.imageLogo}',
//                                 size: 40,
//                               ),
//                             ),
//                             SizedBox(width: 5.w),
//                             Expanded(
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   SizedBox(
//                                     child: SingleChildScrollView(
//                                       scrollDirection: Axis.horizontal,
//                                       child: Row(
//                                         mainAxisSize: MainAxisSize.min,
//                                         children: [
//                                           GestureDetector(
//                                             onTap: () {
//                                               if (uId != post.user?.id) {
//                                                 Navigator.pushNamed(
//                                                   context,
//                                                   Routes.visitedProfileScreen,
//                                                   arguments: {
//                                                     'visitorId': uId!,
//                                                     'profileUserId':
//                                                         post.user!.id,
//                                                     'profileusername':
//                                                         post.user!.userName,
//                                                   },
//                                                 );
//                                               } else {
//                                                 Constants.showToast(
//                                                   msg:
//                                                       "you can manage your profile from the settings",
//                                                 );
//                                               }
//                                             },
//                                             child: Row(
//                                               mainAxisSize: MainAxisSize.min,
//                                               children: [
//                                                 post.user?.firstName
//                                                             ?.trim()
//                                                             .isNotEmpty ==
//                                                         true
//                                                     ? Text(
//                                                         '${post.user!.firstName!} ${post.user!.lastName ?? ""}'
//                                                             .trim(),
//                                                         style:
//                                                             TextStyles.gfontsectionname(
//                                                               context,
//                                                             ),
//                                                       )
//                                                     : const SizedBox.shrink(),
//                                                 SizedBox(width: 1.w),
//                                                 if (post.isVerified ?? false)
//                                                   Image.asset(
//                                                     'assets/images/T.png',
//                                                     height: 16.h,
//                                                     width: 16.w,
//                                                   ),
//                                               ],
//                                             ),
//                                           ),
//                                           SizedBox(width: 1.w),
//                                           GestureDetector(
//                                             onTap: () {
//                                               if (uId != post.user?.id) {
//                                                 Navigator.pushNamed(
//                                                   context,
//                                                   Routes.visitedProfileScreen,
//                                                   arguments: {
//                                                     'visitorId': uId!,
//                                                     'profileUserId':
//                                                         post.user?.id,
//                                                     'profileusername':
//                                                         post.user?.userName,
//                                                   },
//                                                 );
//                                               } else {
//                                                 Constants.showToast(
//                                                   msg:
//                                                       "you can manage your profile from the settings",
//                                                 );
//                                               }
//                                             },
//                                             child:
//                                                 post.user?.firstNameArabic
//                                                         ?.trim()
//                                                         .isNotEmpty ==
//                                                     true
//                                                 ? Text(
//                                                     '${post.user!.firstNameArabic!} ${post.user!.lastNameArabic ?? ""}',
//                                                     style:
//                                                         TextStyles.gfontsectionname(
//                                                           context,
//                                                         ).copyWith(
//                                                           fontWeight:
//                                                               FontWeight.w900,
//                                                         ),
//                                                   )
//                                                 : const SizedBox.shrink(),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ),
//                                   SizedBox(height: 2.h),
//                                   Builder(
//                                     builder: (context) {
//                                       final text = () {
//                                         if (!isrent) {
//                                           return "${roles ?? ''} | ${profileType ?? ''} | ${user?.businessCity ?? ''} | ${profileBusinessActivity1 ?? ''} | ${profileBusinessActivity1 ?? ''} | ${profileBusinessActivity2 ?? ''}";
//                                         } else {
//                                           return "${roles ?? ''} | ${profileType ?? ''} | ${user?.businessCity ?? ''} | ${profileBusinessZone ?? ''}";
//                                         }
//                                       }();

//                                       return Text(
//                                         text,
//                                         maxLines: 2,
//                                         overflow: TextOverflow.ellipsis,
//                                         style:
//                                             MediaQuery.of(context).size.width <=
//                                                 360
//                                             ? TextStyles.osecondary8Text(
//                                                 context,
//                                               )
//                                             : TextStyles.osecondary9Text(
//                                                 context,
//                                               ),
//                                       );
//                                     },
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       GestureDetector(
//                         onTap: () {
//                           print(
//                             "post id: ${post.post?.id} isverified: ${post.isVerified}",
//                           );
//                         },
//                         child: Row(
//                           children: [
//                             Image.asset(
//                               'assets/images/3dots.png',
//                               width: 22.0,
//                               height: 22.0,
//                               fit: BoxFit.contain,
//                               color: Theme.of(context).primaryColor,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                   verticalSpace(3.h),
//                   Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [Expanded(child: CarDetails(postModel: post))],
//                   ),
//                   BlocProvider(
//                     create: (_) => PostThumbnailCubit(dio),
//                     child: PostImages(
//                       postModel: post,
//                       showGridView: showGridView,
//                       onShowGridViewChanged: (value) {
//                         setState(() {
//                           showGridView = value;
//                         });
//                       },
//                     ),
//                   ),
//                   if (!isrent) ...[
//                     isAuctionUsed
//                         ? UsedAuction(
//                             postModel: post,
//                             showGridView: showGridView,
//                           )
//                         : isDamage
//                         ? SellDamage(
//                             postModel: post,
//                             showGridView: showGridView,
//                           )
//                         : SellUsedDetailes(
//                             postModel: post,
//                             showGridView: showGridView,
//                           ),
//                   ],
//                   if (isrent) RentPricenNew(postModel: post),
//                   horizontalSpace(15.0),
//                   PostIcons(postModel: post, postId: post.post?.id ?? 0),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:dio/dio.dart';

import '../../../../../../injection.dart';
import '../../../../../../core/networking/api_service.dart';
import '../../../../../../core/shared_constants.dart';
import '../../../../../../core/theming/colors.dart';
import '../../../../../../core/theming/styles.dart';
import '../../../../../../core/widgets/damarota_logo.dart';
import '../../../../../../generated/l10n.dart';
import '../../../../../post/cubit/post_thumbnail_cubit.dart';
import '../../../../../post/model/post_model.dart';
import '../../../../../post/post_view.dart';
import '../../../../../sub_categories/sub_category_screen.dart';

class PreviewPostScreenCopy extends StatefulWidget {
  final Post? post;
  final int? postId;
  final String? userId;

  const PreviewPostScreenCopy({Key? key, this.post, this.postId, this.userId})
    : assert(
        post != null || postId != null,
        'Either post or postId must be provided',
      ),
      super(key: key);

  @override
  State<PreviewPostScreenCopy> createState() => _PreviewPostScreenCopyState();
}

class _PreviewPostScreenCopyState extends State<PreviewPostScreenCopy> {
  Post? _loadedPost;
  bool _isLoading = false;
  bool _hasError = false;
  bool _isServerError = false;
  String? _debugError;

  Post? get _effectivePost => widget.post ?? _loadedPost;

  @override
  void initState() {
    super.initState();
    if (widget.post == null && widget.postId != null) {
      _fetchPost();
    }
  }

  Future<void> _fetchPost() async {
    if (widget.postId == null) return;
    setState(() {
      _isLoading = true;
      _hasError = false;
      _isServerError = false;
      _debugError = null;
    });
    try {
      final api = getIt<ApiService>();
      final listPost = await api.getOnePost(
        widget.postId!,
        widget.userId ?? uId ?? '',
      );

      final post = listPost.result != null && listPost.result!.isNotEmpty
          ? listPost.result!.first
          : null;
      if (mounted) {
        setState(() {
          _loadedPost = post;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ [PreviewPostScreenCopy] getOnePost failed: $e');
      final isServer =
          e is DioException &&
          e.response?.statusCode != null &&
          e.response!.statusCode! >= 500;
      if (mounted) {
        setState(() {
          _hasError = true;
          _isServerError = isServer;
          _debugError = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final post = _effectivePost;

    if (post == null) {
      if (_isLoading) {
        return Scaffold(
          appBar: AppBar(
            title: const DamarotaAppBarLogo(),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                SizedBox(height: 16.h),
                Text(S.of(context).loadingDots),
              ],
            ),
          ),
        );
      }
      if (_hasError) {
        return Scaffold(
          appBar: AppBar(
            title: const DamarotaAppBarLogo(),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: 56.sp,
                    color: ColorsManager.gray(context),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    _isServerError
                        ? S.of(context).serverErrorTryAgain
                        : S.of(context).failedToLoadPost,
                    style: TextStyles.font16BlackBold(context),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 24.h),
                  ElevatedButton(
                    onPressed: _fetchPost,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorsManager.deepGold(context),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: 24.w,
                        vertical: 12.h,
                      ),
                    ),
                    child: Text(
                      S.of(context).tryAgain,
                      style: TextStyles.font14WhiteBold(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      return const SizedBox.shrink();
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        centerTitle: false,
        titleSpacing: -5.w,
        automaticallyImplyLeading: false,
        leadingWidth: 30.w,
        title: const DamarotaAppBarLogo(),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: BlocProvider(
          create: (_) => PostThumbnailCubit(dio),
          child: PostView(
            postModel: post,
            index: 0,
            listLenth: 1,
            postsToShow: [post],
            // real, saved post → full like/save/share/call icons show up
          ),
        ),
      ),
    );
  }
}
