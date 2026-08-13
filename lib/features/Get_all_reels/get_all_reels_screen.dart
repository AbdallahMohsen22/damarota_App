import 'package:cached_network_image/cached_network_image.dart';
import 'package:damarota_new/features/Get_all_reels/cuibt/all_reels_state.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dart:typed_data';
import '../../core/helpers/spacing.dart';
import '../../core/networking/api_constants.dart';
import '../../core/routing/routes.dart';
import '../../core/services/reel_cache_service.dart';
import '../../core/theming/colors.dart';
import '../../core/theming/styles.dart';
import '../../generated/assets.dart';
import '../reels/model/reels_model.dart';
import 'cuibt/all_reels_cuibt.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:damarota_new/generated/l10n.dart';

class AllReelsScreen extends StatefulWidget {
  final int subcatid;
  final String? userid;
  final String? businessGate;
  const AllReelsScreen({
    super.key,
    required this.subcatid,
    required this.userid,
    this.businessGate,
  });

  @override
  State<AllReelsScreen> createState() => _AllReelsScreenState();
}

class _AllReelsScreenState extends State<AllReelsScreen> {
  bool _isSortedByNewest = true;

  void sortReelsByDate(List<Reel> reels) {
    reels.sort((a, b) {
      DateTime dateA = a.reel.createdAt;
      DateTime dateB = b.reel.createdAt;

      return _isSortedByNewest
          ? dateB.compareTo(dateA) // الأحدث أولًا
          : dateA.compareTo(dateB); // الأقدم أولًا
    });
  }

  @override
  void dispose() {
    _isSortedByNewest = true;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final cubit = AllReelsCubit(Dio());
        if (widget.userid != null && widget.userid!.isNotEmpty) {
          cubit.fetchReels(
            catId: widget.subcatid,
            userId: widget.userid!,
            gate: widget.businessGate,
            pageSize: 1000,
          );
        } else {
          cubit.fetchReels(
            catId: widget.subcatid,
            gate: widget.businessGate,
            pageSize: 1000,
          );
        }
        return cubit;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          titleSpacing: 0,
          title: Text(
            S.of(context).trendsList,
            style: TextStyles.font15BlackBold(context),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            InkWell(
              onTap: () {
                setState(() {
                  _isSortedByNewest = !_isSortedByNewest;
                });
              },
              child: Container(
                margin: EdgeInsets.only(right: 8.w),
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFD2B095),
                      Color(0xFFB49076),
                      Color(0xFFA67F62),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _isSortedByNewest
                          ? S.of(context).sortNewest
                          : S.of(context).sortOldest,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Image.asset(
                      Assets.imagesSort,
                      height: 20,
                      width: 20,
                      color: Colors.black,
                    ),
                  ],
                ),
              ),
            ),
            horizontalSpace(8),
          ],
        ),
        // appBar: AppBar(
        //   backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        //   title:  Text(
        //     'Trends List',
        //     style: TextStyles.font20BlackBold(context)
        //   ),
        //   leading: IconButton(
        //     onPressed: () => Navigator.pop(context),
        //     icon:  Icon(Icons.arrow_back_ios_new_outlined,color: ColorsManager.deepGold(context),),
        //   ),
        //   actions: [
        //     InkWell(
        //       onTap: () {
        //         setState(() {
        //           _isSortedByNewest = !_isSortedByNewest;
        //         });
        //       },
        //       child: Row(
        //         mainAxisSize: MainAxisSize.min,
        //         children: [
        //           Text(
        //             _isSortedByNewest ? ' Newest' : ' Oldest',
        //             style: TextStyles.font10BlackBold(context)
        //           ),
        //           SizedBox(width: 5.w,),
        //           Image.asset(Assets.imagesSort, height: 30, width: 30, color: ColorsManager.deepGold(context),),
        //         ],
        //       ),
        //     ),
        //     horizontalSpace(8),
        //   ],
        // ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          child: BlocBuilder<AllReelsCubit, AllReelsState>(
            builder: (context, state) {
              if (state is ReelsLoading) {
                return const Center(child: CupertinoActivityIndicator());
              } else if (state is ReelsLoaded) {
                List<Reel> sortedReels = [...state.reels];
                sortReelsByDate(sortedReels);

                // return GridView.builder(
                //   padding: EdgeInsets.symmetric(vertical: 0.h,horizontal: 5),
                //   gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                //     crossAxisCount: 3,
                //     childAspectRatio: 0.7,
                //     crossAxisSpacing: 8,
                //     mainAxisSpacing: 8,
                //   ),
                //   itemCount: sortedReels.length,
                //   itemBuilder: (context, index) {
                //     final displayedReel = sortedReels[index];
                //     return _buildReelCard(context, displayedReel, state.reels); // القائمة الأصلية
                //   },
                // );
                return GridView.builder(
                  padding: EdgeInsets.zero,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 0.7,
                    crossAxisSpacing: 0,
                    mainAxisSpacing: 0,
                  ),
                  itemCount: sortedReels.length,
                  itemBuilder: (context, index) {
                    final displayedReel = sortedReels[index];
                    return _buildReelCard(context, displayedReel, state.reels);
                  },
                );
              } else if (state is ReelsError) {
                return Center(
                  child: Text(S.of(context).errorWithMessage(state.message)),
                );
              } else {
                return Center(child: Text(S.of(context).noDataAvailable));
              }
            },
          ),
        ),
      ),
    );
  }

  Widget _buildReelCard(
    BuildContext context,
    Reel reel,
    List<Reel> originalList,
  ) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: const Color(0xFFA67F62).withOpacity(0.5),
          width: 0.5,
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(child: _buildMedia(context, reel, originalList)),

          // bottom gradient scrim
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                ),
              ),
            ),
          ),

          // view count badge
          Positioned(
            top: 4,
            right: 4,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFD2B095),
                    Color(0xFFB49076),
                    Color(0xFFA67F62),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.remove_red_eye,
                    size: 10,
                    color: Colors.black,
                  ),
                  SizedBox(width: 3.w),
                  Text(
                    reel.reel.viewCount! >= 1000
                        ? "${(reel.reel.viewCount! / 1000).toStringAsFixed(1)}k"
                        : reel.reel.viewCount.toString(),
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 9.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // user info
          Positioned(
            bottom: 5,
            left: 4,
            right: 4,
            child: Row(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.rectangle,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: const Color(0xFFD2B095),
                      width: 1,
                    ),
                    image: DecorationImage(
                      image: CachedNetworkImageProvider(
                        "${ApiConstants.imageApi}${reel.user.imageCover}",
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: Text(
                    reel.user.userName,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w600,
                      shadows: const [
                        Shadow(
                          color: Colors.black,
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  // Widget _buildReelCard(BuildContext context, Reel reel, List<Reel> originalList) {
  //   final screenWidth = MediaQuery.of(context).size.width;
  //   final cardHeight = (screenWidth / 3) * (16 / 9);
  //
  //   return SizedBox(
  //     height: cardHeight,
  //     width: double.infinity,
  //     child: Card(
  //       color: ColorsManager.deepGold(context),
  //       margin: EdgeInsets.symmetric(vertical: 10.h),
  //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(1)),
  //       elevation: 10,
  //       child: Stack(
  //         children: [
  //           Center(child: _buildMedia(context, reel, originalList)),
  //           Positioned(
  //             top: 6,
  //             right: 6,
  //             child: Container(
  //               padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
  //               decoration: BoxDecoration(
  //                 color: Colors.black.withOpacity(0.5),
  //                 borderRadius: BorderRadius.circular(8),
  //               ),
  //               child: Row(
  //                 children: [
  //                   Icon(
  //                     Icons.remove_red_eye,
  //                     size: 12.sp,
  //                     color: Colors.white,
  //                   ),
  //                   SizedBox(width: 4.w),
  //                   Text(
  //                     reel.reel.viewCount! >= 1000
  //                         ? "${(reel.reel.viewCount! / 1000).toStringAsFixed(1)}k"
  //                         : reel.reel.viewCount.toString(),
  //                     style: TextStyle(
  //                       color: Colors.white,
  //                       fontSize: 10.sp,
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ),
  //
  //           Positioned(
  //             bottom: 10,
  //             left: 5,
  //             right: 10,
  //             child: Row(
  //               mainAxisAlignment: MainAxisAlignment.center,
  //               crossAxisAlignment: CrossAxisAlignment.center,
  //               children: [
  //                 Container(
  //                   width: 25,
  //                   height: 25,
  //                   decoration: BoxDecoration(
  //                     borderRadius: BorderRadius.circular(0),
  //                     image: DecorationImage(
  //                       image: CachedNetworkImageProvider(
  //                         "${ApiConstants.imageApi}${reel.user.imageCover}",
  //                       ),
  //                       fit: BoxFit.cover,
  //                     ),
  //                   ),
  //                 ),
  //                 SizedBox(width: 8.w),
  //                 Expanded(
  //                   child: Text(
  //                     reel.user.userName,
  //                     style: TextStyles.font11WhiteBold(context),
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget _buildMedia(BuildContext context, Reel reel, List<Reel> originalList) {
    String videoUrl = "${ApiConstants.imageApi}${reel.reel.reelsPath}";

    return FutureBuilder<Uint8List?>(
      future: getThumbnail(videoUrl),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            color: Colors.black,
            child: const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          );
        } else if (snapshot.hasError ||
            !snapshot.hasData ||
            snapshot.data == null) {
          return const Center(
            child: Icon(
              Icons.image_not_supported_outlined,
              color: Colors.white,
            ),
          );
        } else {
          return GestureDetector(
            onTap: () {
              final initialIndex = originalList.indexWhere(
                (r) => r.reel.storyId == reel.reel.storyId,
              );
              Navigator.pushNamed(
                context,
                Routes.fullScreenMediaScreenReels,
                arguments: {
                  'allReels': originalList,
                  'userid': widget.userid,
                  'initialIndex': initialIndex,
                  'isprofile': false,
                  'subcat': widget.subcatid,
                },
              );
            },
            child: Image.memory(
              snapshot.data!,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
          );
        }
      },
    );
  }

  // Future<Uint8List?> getThumbnail(String videoUrl) async {
  //   try {
  //     final thumb = await VideoThumbnail.thumbnailData(
  //       video: videoUrl,
  //       imageFormat: ImageFormat.JPEG,
  //       maxWidth: 300,
  //       maxHeight: 400,
  //       quality: 75,
  //     );
  //     return thumb;
  //   } catch (e) {
  //     print("Error generating thumbnail: $e");
  //     return null;
  //   }
  // }

  Future<Uint8List?> getThumbnail(String videoUrl) async {
    return ThumbnailCacheService.getThumbnail(videoUrl);
  }
}
