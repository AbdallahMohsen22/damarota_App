import 'package:cached_network_image/cached_network_image.dart';
import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/routing/routes.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/core/widgets/app_text_booton.dart';
import 'package:damarota_new/features/category_car_search/cubit/search_body_category_cubit.dart';
import 'package:damarota_new/features/filtering_sorting/cubit/sorrting_cubit.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/trade_screens/trade_zone_screens/motor_zone/cubit/motor_zone_cubit.dart';
import 'package:damarota_new/features/home/show_need_login_sheet.dart';
import 'package:damarota_new/features/post/post_view.dart';
import 'package:damarota_new/features/reels/model/reels_model.dart';
import 'package:damarota_new/features/stories/model/stories_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:damarota_new/core/widgets/threshold_scroll_to_hide.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:visibility_detector/visibility_detector.dart';
import '../../../../../../core/helpers/custome_loader.dart';
import '../../../../../../core/helpers/indicator.dart';
import '../../../../../../core/live_updates_bus.dart';
import '../../../../../../core/networking/api_constants.dart';
import '../../../../../../core/services/reel_cache_service.dart';
import '../../../../../../core/shared_constants.dart';
import '../../../../../../core/theming/gradientscolor.dart';
import '../../../../../../core/widgets/reusableborderedimage.dart';
import '../../../../../../generated/assets.dart';
import '../../../../../Get_all_reels/cuibt/all_reels_cuibt.dart';
import '../../../../../Get_all_reels/cuibt/all_reels_state.dart';
import '../../../../../Get_all_stories/cuibt/all_stories_cuibt.dart';
import '../../../../../Get_all_stories/cuibt/all_stories_state.dart';
import '../../../../../category_car_search/category_car_search.dart';
import '../../../../../compare/compare_sheet.dart';
import '../../../../../filtering_sorting/filter.dart';
import '../../../../../filtering_sorting/fillter_scren.dart';
import '../../../../../filtering_sorting/sort_filter_variable.dart';
import '../../../../../follow/follow_cuibt.dart';
import '../../../../../like_on_reels_story/cuibt/like_reel_story_cuibt.dart';
import '../../../../../my_today_motors/cuibt/today_motor_cuibt.dart';
import '../../../../../post/cubit/post_thumbnail_cubit.dart';
import '../../../../../post/model/post_model.dart';
import '../../../../../post/widgets/full_post_overlay.dart';
import '../../../../../post/widgets/grid_post_card.dart';
import '../../../../../search/search_sheet.dart';
import '../../../../../share/SteeringBottomBar.dart';
import '../../../../../sub_categories/sub_category_screen.dart';
import 'motor_zone/cubit/motor_zone_state.dart';
import 'motor_zone/price_budget/search_price_cubit.dart';
import 'motor_zone/widget/today_motors_screen.dart';
import 'dart:typed_data';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'dart:async';
import 'package:damarota_new/generated/l10n.dart';

// ✅ KEY CHANGE #1: Voice Search Modal - Simplified UI (Lines with Changes)
// ✅ KEY CHANGE #2: Sort Button - Changed to BottomSheet instead of Navigator.push

class MotorZoneScreen extends StatefulWidget {
  final int mainCategoryId;
  final int subCategoryId;
  final String? businessGate;
  final String? conditionMotor;
  final int? initialPostId;

  const MotorZoneScreen({
    super.key,
    required this.mainCategoryId,
    required this.subCategoryId,
    this.businessGate,
    this.conditionMotor,
    this.initialPostId,
  });

  @override
  State<MotorZoneScreen> createState() => _MotorZoneScreenState();
}

class _MotorZoneScreenState extends State<MotorZoneScreen>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  late final AllStoriesCubit _storiesCubit;
  late final AllReelsCubit _reelsCubit;
  late final TodayMotorCubit _todayMotorCubit;

  TabController? _mainTabController;
  TabController? _sellTabController;
  TabController? _auctionTabController;
  TabController? _storyTabController;

  String ssortBusinessGate = 'Sell';
  String ssortConditionMotor = 'New';

  int mainTabIndex = 0;
  int sellTabIndex = 0;
  int auctionTabIndex = 0;

  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _spokenText = '';
  int currentIndex = 0;

  Timer? _viewTimer;
  int? lastViewedPostId;

  // String get _topSectionGate =>
  //     widget.subCategoryId == 16 ? 'Rental' : ssortBusinessGate;

  // String get _topSectionGate => widget.subCategoryId == 16
  //     ? 'Rental'
  //     : ssortBusinessGate; // للريلز فقط - سيبها زي ما هي

  // String? get _storiesGate =>
  //     widget.subCategoryId == 16 ? null : ssortBusinessGate;

  // int get _todayMotorSubCatId =>
  //     widget.subCategoryId == 16 ? 2 : widget.subCategoryId;

  // String? get _todayMotorGate =>
  //     widget.subCategoryId == 16 ? null : ssortBusinessGate;
  // الريلز: الرينت من غير Gate/Condition خالص، التريد بـ Gate+Condition
  String? get _reelsGate =>
      widget.subCategoryId == 16 ? null : ssortBusinessGate;
  String? get _reelsCondition =>
      widget.subCategoryId == 16 ? null : ssortConditionMotor;

  // الستوريز: نفس منطق الريلز بالظبط
  String? get _storiesGate =>
      widget.subCategoryId == 16 ? null : ssortBusinessGate;
  String? get _storiesCondition =>
      widget.subCategoryId == 16 ? null : ssortConditionMotor;

  // ✅ التيربو: استخدم القيمة الحقيقية زي ما هي (كانت بتتحول لـ 2 غلط)
  int get _todayMotorSubCatId => widget.subCategoryId;

  String? get _todayMotorGate =>
      widget.subCategoryId == 16 ? null : ssortBusinessGate;

  String get _topSectionStorageKey =>
      '${widget.mainCategoryId}-${widget.subCategoryId}-$ssortBusinessGate'; // ✅ بدل _topSectionGate
  bool isGridView = false;

  int _lastSeenStoriesVersion = 0;
  int _lastSeenReelsVersion = 0;
  int _lastSeenTodayMotorVersion = 0;

  @override
  void initState() {
    super.initState();

    final cubit = context.read<MotorZoneCubit>();

    _storiesCubit = context.read<AllStoriesCubit>();
    _reelsCubit = context.read<AllReelsCubit>();
    _todayMotorCubit = context.read<TodayMotorCubit>();

    _lastSeenStoriesVersion = AllStoriesCubit.refreshVersion;
    _lastSeenReelsVersion = AllReelsCubit.refreshVersion;
    _lastSeenTodayMotorVersion = TodayMotorCubit.refreshVersion;

    LiveUpdatesBus.storiesVersion.addListener(_onStoriesLiveUpdate);
    LiveUpdatesBus.reelsVersion.addListener(_onReelsLiveUpdate);
    LiveUpdatesBus.todayMotorVersion.addListener(_onTodayMotorLiveUpdate);

    _initializeTabs();
    _initializeSpeech();

    final mainCategoryId = widget.mainCategoryId;
    final subCategoryId = widget.subCategoryId;

    cubit.setCategory(mainCategoryId, subCategoryId);

    if (widget.businessGate != null) {
      ssortBusinessGate = widget.businessGate!;
    }

    if (widget.conditionMotor != null) {
      ssortConditionMotor = widget.conditionMotor!;
    }

    _loadTopSectionData();

    if (widget.initialPostId != null) {
      _initializeFromMention(cubit, mainCategoryId, subCategoryId);
    } else {
      if (widget.businessGate != null && widget.conditionMotor != null) {
        cubit.getPosts(
          mainCategoryId: mainCategoryId,
          subCategoryId: subCategoryId,
        );
      } else {
        cubit.restoreLastCategory().then((_) {
          final gate = cubit.businessGate ?? 'Sell';
          final condition = cubit.conditionMotor ?? 'New';

          ssortBusinessGate = gate;
          ssortConditionMotor = condition;

          cubit.loadAllInitialPosts();
          _loadTopSectionData();

          if (mounted) setState(() {});
        });
      }
    }

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        final cubit = MotorZoneCubit.get(context);
        final allPosts = <Post>[];

        final categories = ['Sell', 'Auction'];
        final conditions = ['New', 'Damage', 'Used'];

        for (var gate in categories) {
          for (var condition in conditions) {
            final posts = cubit.getPostsToShow(gate, condition);
            allPosts.addAll(posts);
          }
        }

        if (cubit.isFilterActive && cubit.filteredPosts != null) {
          allPosts.addAll(cubit.filteredPosts!);
        }

        if (allPosts.isNotEmpty && uId != null) {
          context.read<FollowCubit>().initializeFromPosts(allPosts, uId!);
        }
      }
    });

    // cubit.scrollController.addListener(() {
    //   if (!cubit.isManualScroll) {
    //     final offset = cubit.scrollController.offset;
    //     final itemHeight = 370;
    //     final newIndex = (offset / itemHeight).round();

    //     if (newIndex != currentIndex) {
    //       setState(() {
    //         currentIndex = newIndex;
    //       });
    //     }
    //   }
    // });
    // cubit.scrollController.addListener(() {
    //   // FIX: this pixel-height estimate assumes a single-column list at a
    //   // fixed 370px card height. It's only valid for list view — grid view
    //   // tracks currentIndex itself via VisibilityDetector below.
    //   if (isGridView) return;

    //   if (!cubit.isManualScroll) {
    //     final offset = cubit.scrollController.offset;
    //     final itemHeight = 370;
    //     final newIndex = (offset / itemHeight).round();

    //     if (newIndex != currentIndex) {
    //       setState(() {
    //         currentIndex = newIndex;
    //       });
    //     }
    //   }
    // });
    const combos = [
      ['Sell', 'New'],
      ['Sell', 'Damage'],
      ['Sell', 'Used'],
      ['Auction', 'Damage'],
      ['Auction', 'Used'],
    ];
    for (final combo in combos) {
      final gate = combo[0], condition = combo[1];
      final controller = cubit.scrollControllerFor(gate, condition);
      controller.addListener(() {
        if (isGridView) return;
        if (ssortBusinessGate != gate || ssortConditionMotor != condition)
          return;
        if (!cubit.isManualScroll) {
          final offset = controller.offset;
          final itemHeight = 370;
          final newIndex = (offset / itemHeight).round();
          if (newIndex != currentIndex) {
            setState(() => currentIndex = newIndex);
          }
        }
      });
    }
  }

  void _onStoriesLiveUpdate() {
    if (!mounted) return;
    _storiesCubit.fetchStories(
      catId: widget.subCategoryId,
      gate: _storiesGate,
      forceRefresh: true,
      page: 1,
      pageSize: 20,
    );
  }

  void _onReelsLiveUpdate() {
    if (!mounted) return;
    final effectiveUserId = (uId != null && uId!.isNotEmpty)
        ? uId!
        : guestUserId;
    _reelsCubit.fetchReels(
      catId: widget.subCategoryId,
      userId: effectiveUserId,
      // gate: _topSectionGate,
      gate: _reelsGate,
      forceRefresh: true,
      page: 1,
      pageSize: 20,
    );
  }

  void _onTodayMotorLiveUpdate() {
    if (!mounted) return;
    final effectiveUserId = (uId != null && uId!.isNotEmpty)
        ? uId!
        : guestUserId;
    _todayMotorCubit.getAllTodayMotor(
      subCatId: _todayMotorSubCatId,
      userId: effectiveUserId,
      businessGate: _todayMotorGate,
      forceRefresh: true,
    );
  }

  void _refreshTopSectionIfNeeded() {
    final changed =
        AllStoriesCubit.refreshVersion != _lastSeenStoriesVersion ||
        AllReelsCubit.refreshVersion != _lastSeenReelsVersion ||
        TodayMotorCubit.refreshVersion != _lastSeenTodayMotorVersion;

    if (changed) {
      _lastSeenStoriesVersion = AllStoriesCubit.refreshVersion;
      _lastSeenReelsVersion = AllReelsCubit.refreshVersion;
      _lastSeenTodayMotorVersion = TodayMotorCubit.refreshVersion;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadTopSectionData(forceRefresh: true);
      });
    }
  }

  void _loadTopSectionData({bool forceRefresh = false}) {
    _storiesCubit.fetchStories(
      catId: widget.subCategoryId,
      gate: _storiesGate,
      condition: _storiesCondition,
      forceRefresh: forceRefresh,
      page: 1,
      pageSize: 20,
    );

    final effectiveUserId = (uId != null && uId!.isNotEmpty)
        ? uId!
        : guestUserId;

    _reelsCubit.fetchReels(
      catId: widget.subCategoryId,
      userId: effectiveUserId,
      gate: _reelsGate,
      condition: _reelsCondition,
      forceRefresh: forceRefresh,
      page: 1,
      pageSize: 20,
    );

    _todayMotorCubit.getAllTodayMotor(
      subCatId: _todayMotorSubCatId,
      userId: effectiveUserId,
      businessGate: _todayMotorGate,
      forceRefresh: forceRefresh,
    );
  }

  void _initializeFromMention(
    MotorZoneCubit cubit,
    int? mainCategoryId,
    int? subCategoryId,
  ) {
    ssortBusinessGate = widget.businessGate ?? 'Sell';
    ssortConditionMotor = widget.conditionMotor ?? 'New';
    cubit.loadAllInitialPosts();

    cubit.getPosts(
      mainCategoryId: mainCategoryId!,
      subCategoryId: subCategoryId!,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _setupTabsBasedOnGateAndCondition();
      _scrollToPost(widget.initialPostId!, cubit);
    });
  }

  void _setupTabsBasedOnGateAndCondition() {
    if (ssortBusinessGate == 'Auction') {
      _mainTabController?.animateTo(1);

      if (ssortConditionMotor == 'Used') {
        _auctionTabController?.animateTo(1);
      } else {
        _auctionTabController?.animateTo(0);
      }
    } else {
      _mainTabController?.animateTo(0);

      if (ssortConditionMotor == 'Damage') {
        _sellTabController?.animateTo(1);
      } else if (ssortConditionMotor == 'Used') {
        _sellTabController?.animateTo(2);
      } else {
        _sellTabController?.animateTo(0);
      }
    }

    setState(() {});
  }

  void _scrollToPost(int postId, MotorZoneCubit cubit) {
    Future.delayed(const Duration(milliseconds: 500), () {
      final index = cubit.postsToShow.indexWhere(
        (post) => post.post?.id == postId,
      );
      if (index >= 0) {
        final itemHeight = 370.0;
        final offset = index * itemHeight;

        cubit.setManualScroll(true);
        cubit.scrollController.jumpTo(offset);
        cubit.setManualScroll(false);

        print("✅ تم السحب إلى البوست رقم $postId في الموقع $index");
      } else {
        print("❌ لم يتم العثور على البوست بـ ID: $postId");
      }
    });
  }

  Future<void> _initializeTabs() async {
    _mainTabController = TabController(
      length: 2,
      vsync: this,
      animationDuration: const Duration(milliseconds: 100),
    );
    _sellTabController = TabController(length: 3, vsync: this);
    _auctionTabController = TabController(length: 2, vsync: this);
    _storyTabController = TabController(length: 3, vsync: this);

    print("Sell TabController length: ${_sellTabController?.length}");
    setState(() {});
  }

  void _updateMainTabs(int index) {
    setState(() {
      ssortBusinessGate = index == 0 ? 'Sell' : 'Auction';
    });

    final cubit = context.read<MotorZoneCubit>();
    final mainCategoryId = cubit.mainCategoryId ?? 1;
    final subCategoryId = cubit.subCategoryId ?? 1;

    if (index == 0) {
      cubit.getPosts(
        mainCategoryId: mainCategoryId,
        subCategoryId: subCategoryId,
      );
    } else {
      cubit.getPosts(
        mainCategoryId: mainCategoryId,
        subCategoryId: subCategoryId,
      );
    }

    _refreshStoriesAndReels();
  }

  Future<void> _saveTabIndex(String key, int? index) async {
    final prefs = await SharedPreferences.getInstance();
    if (index != null) {
      await prefs.setInt(key, index);
    }
  }

  void _updateAuctionTabs(int index) {
    setState(() {
      ssortConditionMotor = index == 0 ? 'Damage' : 'Used';
    });

    final cubit = context.read<MotorZoneCubit>();
    final mainCategoryId = cubit.mainCategoryId ?? 1;
    final subCategoryId = cubit.subCategoryId ?? 1;

    cubit.getPosts(
      mainCategoryId: mainCategoryId,
      subCategoryId: subCategoryId,
    );
  }

  void _updateSortingLogic(int index) {
    setState(() {
      ssortConditionMotor = index == 0
          ? 'New'
          : index == 1
          ? 'Damage'
          : 'Used';
    });

    final cubit = context.read<MotorZoneCubit>();
    final mainCategoryId = cubit.mainCategoryId ?? 1;
    final subCategoryId = cubit.subCategoryId ?? 1;

    cubit.getPosts(
      mainCategoryId: mainCategoryId,
      subCategoryId: subCategoryId,
    );
  }

  void _initializeSpeech() {
    _speech = stt.SpeechToText();
  }

  // void _startListening(StateSetter setModalState) async {
  //   try {
  //     print("Starting speech recognition...");

  //     // // ✅ Check if speech recognition is already initialized
  //     // if (!_speech.isAvailable) {
  //     //   print("⚠️ Speech recognition not available on this device");
  //     //   if (mounted) {
  //     //     ScaffoldMessenger.of(context).showSnackBar(
  //     //       SnackBar(
  //     //         content: Text(S.of(context).speechNotAvailable),
  //     //         duration: const Duration(seconds: 2),
  //     //       ),
  //     //     );
  //     //   }
  //     //   return;
  //     // }

  //     bool available = await _speech.initialize(
  //       onStatus: (status) {
  //         print("Status: $status");
  //         if (status == 'done' || status == 'notListening') {
  //           // Speech recognition completed or stopped
  //           print("✅ Speech recognition completed: $status");
  //         }
  //       },
  //       onError: (error) {
  //         print("Error: $error");

  //         // ✅ Handle different error types
  //         if (error.errorMsg.contains('timeout') ||
  //             error.errorMsg.contains('speech_timeout')) {
  //           print("⚠️ Speech timeout - try again");
  //           if (mounted) {
  //             ScaffoldMessenger.of(context).showSnackBar(
  //               SnackBar(
  //                 content: Text(S.of(context).speechTimeoutTryAgain),
  //                 duration: const Duration(seconds: 2),
  //               ),
  //             );
  //           }
  //         } else if (error.errorMsg.contains('permission')) {
  //           print("❌ Microphone permission denied");
  //           if (mounted) {
  //             ScaffoldMessenger.of(context).showSnackBar(
  //               SnackBar(
  //                 content: Text(S.of(context).microphonePermissionRequired),
  //                 duration: const Duration(seconds: 2),
  //               ),
  //             );
  //           }
  //         } else {
  //           print("❌ Speech error: ${error.errorMsg}");
  //         }

  //         // Stop listening on error
  //         setModalState(() {
  //           _isListening = false;
  //         });
  //       },
  //     );

  //     if (available) {
  //       // ✅ Start listening immediately
  //       setModalState(() => _isListening = true);

  //       _speech.listen(
  //         localeId: 'en_US', // Change to 'ar' for Arabic
  //         onResult: (result) {
  //           print("Recognized: ${result.recognizedWords}");

  //           setModalState(() {
  //             _spokenText = result.recognizedWords;
  //           });

  //           // Perform voice search with recognized text
  //           if (result.recognizedWords.isNotEmpty && mounted) {
  //             MotorZoneCubit.get(
  //               context,
  //             ).performVoiceSearch(result.recognizedWords);
  //           }
  //         },
  //         listenMode: stt.ListenMode.confirmation, // Wait for confirmation
  //         cancelOnError: true,
  //         pauseFor: const Duration(seconds: 3), // Stop after 3 seconds silence
  //       );
  //     } else {
  //       print("❌ Speech recognition initialization failed");
  //       if (mounted) {
  //         ScaffoldMessenger.of(context).showSnackBar(
  //           SnackBar(
  //             content: Text(S.of(context).speechInitFailed),
  //             duration: const Duration(seconds: 2),
  //           ),
  //         );
  //       }
  //     }
  //   } catch (e) {
  //     print("❌ Speech initialization exception: $e");
  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Text('Error: $e'),
  //           duration: const Duration(seconds: 2),
  //         ),
  //       );
  //     }
  //   }
  // }

  void _startListening(StateSetter setModalState) async {
    try {
      print("Starting speech recognition...");
      bool available = await _speech.initialize(
        onStatus: (status) => print("Status: $status"),
        onError: (error) => print("Error: $error"),
      );

      if (available) {
        // حدث فورًا حالة الاستماع (قبل بدء الاستماع)
        setModalState(() => _isListening = true);

        _speech.listen(
          localeId: 'en_US', // اللغة الانجليزية
          onResult: (result) {
            setModalState(() {
              _spokenText = result.recognizedWords;
            });

            // نفذ البحث مع كل تحديث للنص
            MotorZoneCubit.get(
              context,
            ).performVoiceSearch(result.recognizedWords);
          },
        );
      } else {
        print("Speech recognition not available.");
      }
    } catch (e) {
      print("Speech initialization failed: $e");
    }
  }

  void _stopListening(StateSetter setModalState) {
    print("Stopping speech recognition...");
    _speech.stop();

    setState(() {
      _isListening = false;
    });
    setModalState(() {
      _isListening = false;
    });
  }

  void _clearTradeScreenCaches() {
    _storiesCubit.clearCacheForCategory(widget.subCategoryId);
    _reelsCubit.clearCacheForCategory(widget.subCategoryId);
    _todayMotorCubit.clearCacheForCategory(widget.subCategoryId);
  }

  @override
  void dispose() {
    _clearTradeScreenCaches();
    _viewTimer?.cancel();
    _speech.stop();
    _speech.cancel();
    _mainTabController?.dispose();
    _sellTabController?.dispose();
    _auctionTabController?.dispose();
    _storyTabController?.dispose();
    LiveUpdatesBus.storiesVersion.removeListener(_onStoriesLiveUpdate);
    LiveUpdatesBus.reelsVersion.removeListener(_onReelsLiveUpdate);
    LiveUpdatesBus.todayMotorVersion.removeListener(_onTodayMotorLiveUpdate);
    super.dispose();
  }

  Widget buildTabWithCounter(
    String tabName,
    int count,
    bool isPortrait, {
    required int tabIndex,
    required TabController? controller, // ✅ nullable
  }) {
    // لو الـ controller لسه مش جاهز، اعرض نص عادي بلون افتراضي
    if (controller == null) {
      return Container(
        height: isPortrait ? 25.h : 75.h,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [Tab(child: Text(tabName))],
        ),
      );
    }

    return Container(
      height: isPortrait ? 25.h : 75.h,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Tab(
            child: Builder(
              builder: (context) {
                return AnimatedBuilder(
                  animation: controller,
                  builder: (context, _) {
                    final isSelected = controller.index == tabIndex;

                    final textWidget = Text(
                      tabName,
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    );

                    return isSelected
                        ? ShaderMask(
                            shaderCallback: (bounds) =>
                                GradientsManager.mainGoldGradient(
                                  context,
                                ).createShader(bounds),
                            blendMode: BlendMode.srcIn,
                            child: textWidget,
                          )
                        : textWidget;
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void didUpdateWidget(covariant MotorZoneScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (ssortBusinessGate != oldWidget.businessGate?.toString() ||
        widget.subCategoryId != oldWidget.subCategoryId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _refreshStoriesAndReels();
        }
      });
    }
  }

  void _refreshStoriesAndReels() {
    _loadTopSectionData(forceRefresh: true);
  }

  bool get _hasAuthenticatedUser => uId != null && uId!.isNotEmpty;

  void _requireLoginOrRun(VoidCallback action) {
    if (_hasAuthenticatedUser) {
      action();
      return;
    }

    showNeedLoginSheet(context);
  }

  bool get _hasAuthenticatedUserOrGuest =>
      (uId != null && uId!.isNotEmpty) ||
      (guestUserId != null && guestUserId!.isNotEmpty);

  void _requireLoginOrRunForAds(VoidCallback action) {
    // For viewing ads, allow both authenticated users AND guests
    if (_hasAuthenticatedUserOrGuest) {
      action();
      return;
    }
    showNeedLoginSheet(context);
  }

  bool isManualScroll = false;

  void onPostViewed(String postId) {
    final cubit = context.read<MotorZoneCubit>();
    int id = int.parse(postId);
    if (postId != cubit.lastViewedPostId) {
      cubit.lastViewedPostId = id;
      cubit.increaseViewCount(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    _refreshTopSectionIfNeeded();
    var mediaQuery = MediaQuery.of(context);
    bool isPortrait = mediaQuery.orientation == Orientation.portrait;
    bool isLandscape = false;
    bool isTablet = MediaQuery.of(context).size.shortestSide > 600;

    return BlocListener<MotorZoneCubit, MotorZoneState>(
      listener: (context, state) {
        if (state is MotorZoneGetAllPostsSuccessState) {
          final cubit = MotorZoneCubit.get(context);
          final allPosts = <Post>[];

          final categories = ['Sell', 'Auction'];
          final conditions = ['New', 'Damage', 'Used'];

          for (var gate in categories) {
            for (var condition in conditions) {
              final posts = cubit.getPostsToShow(gate, condition);
              allPosts.addAll(posts);
            }
          }

          if (cubit.isFilterActive && cubit.filteredPosts != null) {
            allPosts.addAll(cubit.filteredPosts!);
          }

          if (allPosts.isNotEmpty && uId != null) {
            context.read<FollowCubit>().initializeFromPosts(allPosts, uId!);
          }
        }
      },
      child: BlocConsumer<SortingCubits, SortingStates>(
        listener: (context, state) {},
        buildWhen: (previous, current) => previous != current,
        builder: (context, state) {
          final cubit = MotorZoneCubit.get(context);

          return Scaffold(
            extendBody: true,
            bottomNavigationBar: BlocBuilder<MotorZoneCubit, MotorZoneState>(
              builder: (context, state) {
                final cubit = context.read<MotorZoneCubit>();
                final posts = widget.subCategoryId == 16
                    ? cubit.getAllRentalPosts()
                    : cubit.getPostsToShow(
                        ssortBusinessGate,
                        ssortConditionMotor,
                      );

                return SteeringBottomBar(
                  scrollController: cubit.scrollController,
                  currentIndex: currentIndex,
                  listLength: posts.length,
                  onPrevious: () {
                    if (currentIndex > 0) {
                      cubit.setManualScroll(true);
                      setState(() => currentIndex--);
                      Future.delayed(const Duration(milliseconds: 300), () {
                        cubit.setManualScroll(false);
                      });
                    }
                  },
                  onNext: () {
                    if (currentIndex < posts.length - 1) {
                      cubit.setManualScroll(true);
                      setState(() => currentIndex++);
                      Future.delayed(const Duration(milliseconds: 300), () {
                        cubit.setManualScroll(false);
                      });
                    }
                  },
                );
              },
            ),
            appBar: AppBar(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              leading: IconButton(
                icon: Icon(
                  Icons.arrow_back_ios_new,
                  size: 22,
                  color: Theme.of(context).textTheme.bodyLarge!.color,
                ),
                onPressed: () => Navigator.pop(context),
                padding: EdgeInsets.zero,
                constraints: BoxConstraints(minWidth: 40, minHeight: 40),
              ),
              leadingWidth: 30.w,
              titleSpacing: 0.w,
              toolbarHeight: kToolbarHeight,
              automaticallyImplyLeading: false,
              centerTitle: false,
              actions: [
                horizontalSpace(12.w),
                Expanded(
                  child: BlocBuilder<MotorZoneCubit, MotorZoneState>(
                    builder: (context, state) {
                      final cubit = MotorZoneCubit.get(context);
                      final isTablet =
                          MediaQuery.of(context).size.shortestSide > 600;
                      final labelStyle = TextStyle(
                        fontSize: 9.sp,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).textTheme.bodyLarge!.color,
                      );
                      final activeLabelStyle = TextStyle(
                        fontSize: 9.sp,
                        fontWeight: FontWeight.w500,
                        color: ColorsManager.deepGold(context),
                      );
                      return Row(
                        mainAxisAlignment: isTablet
                            ? MainAxisAlignment.spaceEvenly
                            : MainAxisAlignment.center,
                        children: [
                          // Body
                          InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () async {
                              sortBusinessGate = ssortBusinessGate;
                              sortConditionMotor = ssortConditionMotor;
                              sortMiancat = widget.mainCategoryId;
                              sortSubcat = widget.subCategoryId;
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => BlocProvider(
                                    create: (context) =>
                                        SearchBodyCategoryCubit(),
                                    child: const CategoryCarSearchScreen(),
                                  ),
                                ),
                              );
                              if (result != null && result is List<Post>) {
                                cubit.applyFilterWithCustomList(
                                  type: ssortBusinessGate,
                                  condition: ssortConditionMotor,
                                  customPosts: result,
                                );
                              }
                            },
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 4.w,
                                vertical: 2.h,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Image.asset(
                                    'assets/images/car2.png',
                                    fit: BoxFit.fill,
                                    height: 24.h,
                                    width: 24.w,
                                  ),
                                  Text(
                                    S.of(context).bodyLabel,
                                    style: labelStyle,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // Budget
                          InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () async {
                              sortBusinessGate = ssortBusinessGate;
                              sortConditionMotor = ssortConditionMotor;
                              sortMiancat = widget.mainCategoryId;
                              sortSubcat = widget.subCategoryId;
                              sortIsRent =
                                  widget.subCategoryId == 16 ||
                                  ssortBusinessGate == 'Rental';
                              final result = await showModalBottomSheet(
                                context: context,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(20),
                                  ),
                                ),
                                builder: (context) => BlocProvider(
                                  create: (context) => SearchPriceCubit(),
                                  child: const BudgetIndicator(),
                                ),
                              );
                              if (result != null && result is List<Post>) {
                                cubit.applyFilterWithCustomList(
                                  type: ssortBusinessGate,
                                  condition: ssortConditionMotor,
                                  customPosts: result,
                                );
                              }
                            },
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 4.w,
                                vertical: 2.h,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Image.asset(
                                    'assets/images/budget.png',
                                    color: ColorsManager.darkBlue(context),
                                    height: 24.h,
                                    width: 24.w,
                                  ),
                                  Text(
                                    S.of(context).budgetLabel,
                                    style: labelStyle,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // ✅ SORT BUTTON - CHANGED TO BOTTOMSHEET
                          InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () async {
                              sortBusinessGate = ssortBusinessGate;
                              sortConditionMotor = ssortConditionMotor;
                              sortMiancat = widget.mainCategoryId;
                              sortSubcat = widget.subCategoryId;

                              final result = await showModalBottomSheet(
                                context: context,
                                backgroundColor: Theme.of(
                                  context,
                                ).scaffoldBackgroundColor,
                                isScrollControlled: false,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(20),
                                  ),
                                ),
                                builder: (context) => BlocProvider(
                                  create: (context) => SortingCubits(),
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxHeight:
                                          MediaQuery.of(context).size.height *
                                          0.85,
                                    ),
                                    child: const Filter(),
                                  ),
                                ),
                              );

                              if (result != null && result is List<Post>) {
                                cubit.applyFilterWithCustomList(
                                  type: ssortBusinessGate,
                                  condition: ssortConditionMotor,
                                  customPosts: result,
                                );
                                // ✅ إضافة السطر ده
                                if (isGridView) {
                                  setState(() => isGridView = false);
                                }
                              }

                              if (result != null && result is List<Post>) {
                                cubit.applyFilterWithCustomList(
                                  type: ssortBusinessGate,
                                  condition: ssortConditionMotor,
                                  customPosts: result,
                                );
                              }
                            },
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 4.w,
                                vertical: 2.h,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Image.asset(
                                    Assets.imagesSort,
                                    height: 24.h,
                                    width: 24.w,
                                    color: cubit.issortcoloractive
                                        ? ColorsManager.deepGold(context)
                                        : ColorsManager.darkBlue(context),
                                  ),
                                  Text(
                                    S.of(context).sortLabel,
                                    style: cubit.issortcoloractive
                                        ? activeLabelStyle
                                        : labelStyle,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // // ✅ VOICE BUTTON - SIMPLIFIED MODAL
                          // InkWell(
                          //   borderRadius: BorderRadius.circular(6),
                          //   onTap: () {
                          //     sortBusinessGate = ssortBusinessGate;
                          //     sortConditionMotor = ssortConditionMotor;
                          //     sortMiancat = widget.mainCategoryId;
                          //     sortSubcat = widget.subCategoryId;

                          //     // ✅ SIMPLIFIED VOICE SEARCH MODAL
                          //     showModalBottomSheet(
                          //       backgroundColor: Theme.of(
                          //         context,
                          //       ).scaffoldBackgroundColor,
                          //       context: context,
                          //       isScrollControlled: true,
                          //       shape: const RoundedRectangleBorder(
                          //         borderRadius: BorderRadius.vertical(
                          //           top: Radius.circular(16),
                          //         ),
                          //       ),
                          //       builder: (BuildContext context) {
                          //         return BlocProvider.value(
                          //           value: cubit,
                          //           child: StatefulBuilder(
                          //             builder:
                          //                 (
                          //                   BuildContext context,
                          //                   StateSetter setModalState,
                          //                 ) {
                          //                   return Padding(
                          //                     padding: EdgeInsets.only(
                          //                       bottom: MediaQuery.of(
                          //                         context,
                          //                       ).viewInsets.bottom,
                          //                       left: 16,
                          //                       right: 16,
                          //                       top: 16,
                          //                     ),
                          //                     child: Column(
                          //                       mainAxisSize: MainAxisSize.min,
                          //                       children: [
                          //                         // ✅ TITLE ONLY - NO SUBTITLE
                          //                         Text(
                          //                           S.of(context).voiceSearch,
                          //                           style: const TextStyle(
                          //                             fontSize: 20,
                          //                             fontWeight:
                          //                                 FontWeight.bold,
                          //                           ),
                          //                         ),
                          //                         const SizedBox(height: 16),

                          //                         // ✅ VOICE ICON - TAP TO START/STOP
                          //                         InkWell(
                          //                           onTap: _isListening
                          //                               ? () => _stopListening(
                          //                                   setModalState,
                          //                                 )
                          //                               : () => _startListening(
                          //                                   setModalState,
                          //                                 ),
                          //                           child: Image.asset(
                          //                             Assets.imagesVoiceSearch,
                          //                             height: 200,
                          //                             width: 200,
                          //                             color:
                          //                                 ColorsManager.primaryText(
                          //                                   context,
                          //                                 ),
                          //                           ),
                          //                         ),
                          //                         const SizedBox(height: 16),

                          //                         // ✅ LISTENING STATE OR MICROPHONE TEXT
                          //                         AnimatedSwitcher(
                          //                           duration: const Duration(
                          //                             milliseconds: 250,
                          //                           ),
                          //                           child: _isListening
                          //                               ? Column(
                          //                                   key: const ValueKey(
                          //                                     "listening",
                          //                                   ),
                          //                                   children: [
                          //                                     Text(
                          //                                       S
                          //                                           .of(context)
                          //                                           .listeningSpeakNow,
                          //                                       style: TextStyle(
                          //                                         fontSize: 14,
                          //                                         fontWeight:
                          //                                             FontWeight
                          //                                                 .w600,
                          //                                         color:
                          //                                             ColorsManager.deepGold(
                          //                                               context,
                          //                                             ),
                          //                                       ),
                          //                                     ),
                          //                                     const SizedBox(
                          //                                       height: 6,
                          //                                     ),
                          //                                     Row(
                          //                                       mainAxisAlignment:
                          //                                           MainAxisAlignment
                          //                                               .center,
                          //                                       children: List.generate(
                          //                                         5,
                          //                                         (
                          //                                           index,
                          //                                         ) => Padding(
                          //                                           padding:
                          //                                               const EdgeInsets.symmetric(
                          //                                                 horizontal:
                          //                                                     3,
                          //                                               ),
                          //                                           child: AnimatedContainer(
                          //                                             duration: const Duration(
                          //                                               milliseconds:
                          //                                                   300,
                          //                                             ),
                          //                                             curve: Curves
                          //                                                 .easeInOut,
                          //                                             height:
                          //                                                 _isListening
                          //                                                 ? 10.0 +
                          //                                                       (index %
                          //                                                               3) *
                          //                                                           12
                          //                                                 : 8,
                          //                                             width: 6,
                          //                                             decoration: BoxDecoration(
                          //                                               color: ColorsManager.deepGold(
                          //                                                 context,
                          //                                               ),
                          //                                               borderRadius:
                          //                                                   BorderRadius.circular(
                          //                                                     8,
                          //                                                   ),
                          //                                             ),
                          //                                           ),
                          //                                         ),
                          //                                       ),
                          //                                     ),
                          //                                   ],
                          //                                 )
                          //                               : Text(
                          //                                   S
                          //                                       .of(context)
                          //                                       .tapMicrophoneToStart,
                          //                                   key: const ValueKey(
                          //                                     "idle_voice_text",
                          //                                   ),
                          //                                   style: TextStyle(
                          //                                     fontSize: 14,
                          //                                     color:
                          //                                         Theme.of(
                          //                                               context,
                          //                                             )
                          //                                             .textTheme
                          //                                             .bodySmall
                          //                                             ?.color,
                          //                                   ),
                          //                                 ),
                          //                         ),
                          //                         const SizedBox(height: 16),

                          //                         // ✅ BUTTONS
                          //                         Row(
                          //                           children: [
                          //                             Expanded(
                          //                               child: AppTextButton(
                          //                                 // buttonHeight: 40.h,
                          //                                 // buttonWidth: 40.w,
                          //                                 backgroundColor:
                          //                                     ColorsManager.softGold(
                          //                                       context,
                          //                                     ),
                          //                                 buttonText: S
                          //                                     .of(context)
                          //                                     .clearFilters,
                          //                                 textStyle:
                          //                                     TextStyles.font16WhiteSemiBold(
                          //                                       context,
                          //                                     ),
                          //                                 onPressed: () {
                          //                                   context
                          //                                       .read<
                          //                                         MotorZoneCubit
                          //                                       >()
                          //                                       .clearFilters();
                          //                                   setModalState(() {
                          //                                     _spokenText = S
                          //                                         .of(context)
                          //                                         .tapMicrophoneToStart;
                          //                                   });
                          //                                 },
                          //                               ),
                          //                             ),
                          //                             const SizedBox(width: 4),
                          //                             Expanded(
                          //                               child:
                          //                                   BlocBuilder<
                          //                                     MotorZoneCubit,
                          //                                     MotorZoneState
                          //                                   >(
                          //                                     builder: (context, state) {
                          //                                       final updatedCubit =
                          //                                           context
                          //                                               .read<
                          //                                                 MotorZoneCubit
                          //                                               >();

                          //                                       return AppTextButton(
                          //                                         // buttonHeight:
                          //                                         //     40.h,
                          //                                         // buttonWidth:
                          //                                         //     40.w,
                          //                                         backgroundColor:
                          //                                             Theme.of(
                          //                                               context,
                          //                                             ).primaryColor,
                          //                                         buttonText: S
                          //                                             .of(
                          //                                               context,
                          //                                             )
                          //                                             .showResultsWithCount(
                          //                                               updatedCubit.filteredPosts?.length ??
                          //                                                   0,
                          //                                             ),
                          //                                         textStyle:
                          //                                             TextStyles.font16WhiteSemiBold(
                          //                                               context,
                          //                                             ),
                          //                                         onPressed: () {
                          //                                           setModalState(() {
                          //                                             _spokenText = S
                          //                                                 .of(
                          //                                                   context,
                          //                                                 )
                          //                                                 .tapMicrophoneToStart;
                          //                                           });
                          //                                           Navigator.pop(
                          //                                             context,
                          //                                           );
                          //                                         },
                          //                                       );
                          //                                     },
                          //                                   ),
                          //                             ),
                          //                           ],
                          //                         ),
                          //                         SizedBox(height: 24.h),
                          //                       ],
                          //                     ),
                          //                   );
                          //                 },
                          //           ),
                          //         );
                          //       },
                          //     );
                          //   },
                          //   child: Padding(
                          //     padding: EdgeInsets.symmetric(
                          //       horizontal: 4.w,
                          //       vertical: 2.h,
                          //     ),
                          //     child: Column(
                          //       mainAxisSize: MainAxisSize.min,
                          //       children: [
                          //         SizedBox(height: 2.h),
                          //         Image.asset(
                          //           'assets/images/voice_search.png',
                          //           height: 18.h,
                          //           width: 18.w,
                          //           color: ColorsManager.darkBlue(context),
                          //         ),
                          //         SizedBox(height: 4.h),
                          //         Text(
                          //           S.of(context).voiceLabel,
                          //           style: labelStyle,
                          //         ),
                          //       ],
                          //     ),
                          //   ),
                          // ),

                          // ✅ VOICE BUTTON - SIMPLIFIED MODAL
                          InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () {
                              sortBusinessGate = ssortBusinessGate;
                              sortConditionMotor = ssortConditionMotor;
                              sortMiancat = widget.mainCategoryId;
                              sortSubcat = widget.subCategoryId;

                              // ✅ SIMPLIFIED VOICE SEARCH MODAL
                              showModalBottomSheet(
                                backgroundColor: Theme.of(
                                  context,
                                ).scaffoldBackgroundColor,
                                context: context,
                                isScrollControlled: true,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(16),
                                  ),
                                ),
                                builder: (BuildContext context) {
                                  return BlocProvider.value(
                                    value: cubit,
                                    child: StatefulBuilder(
                                      builder:
                                          (
                                            BuildContext context,
                                            StateSetter setModalState,
                                          ) {
                                            return Padding(
                                              padding: EdgeInsets.only(
                                                bottom: MediaQuery.of(
                                                  context,
                                                ).viewInsets.bottom,
                                                left: 16,
                                                right: 16,
                                                top: 16,
                                              ),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  // ✅ TITLE ONLY - NO SUBTITLE
                                                  Text(
                                                    S.of(context).voiceSearch,
                                                    style: const TextStyle(
                                                      fontSize: 20,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 8),

                                                  // ✅ SPOKEN TEXT DISPLAY (shows the word you said, empty by default)
                                                  AnimatedSwitcher(
                                                    duration: const Duration(
                                                      milliseconds: 250,
                                                    ),
                                                    child: _spokenText.isEmpty
                                                        ? const SizedBox.shrink(
                                                            key: ValueKey(
                                                              "empty_spoken_text",
                                                            ),
                                                          )
                                                        : Text(
                                                            _spokenText,
                                                            key: const ValueKey(
                                                              "idle_spoken_text",
                                                            ),
                                                            style: TextStyle(
                                                              fontSize: 16,
                                                              color:
                                                                  Theme.of(
                                                                        context,
                                                                      )
                                                                      .textTheme
                                                                      .bodyLarge!
                                                                      .color,
                                                            ),
                                                            textAlign: TextAlign
                                                                .center,
                                                          ),
                                                  ),
                                                  const SizedBox(height: 16),

                                                  // ✅ VOICE ICON - TAP TO START/STOP
                                                  InkWell(
                                                    onTap: _isListening
                                                        ? () => _stopListening(
                                                            setModalState,
                                                          )
                                                        : () => _startListening(
                                                            setModalState,
                                                          ),
                                                    child: Image.asset(
                                                      Assets.imagesVoiceSearch,
                                                      height: 200,
                                                      width: 200,
                                                      color:
                                                          ColorsManager.primaryText(
                                                            context,
                                                          ),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 16),

                                                  // ✅ LISTENING STATE OR MICROPHONE TEXT
                                                  AnimatedSwitcher(
                                                    duration: const Duration(
                                                      milliseconds: 250,
                                                    ),
                                                    child: _isListening
                                                        ? Column(
                                                            key: const ValueKey(
                                                              "listening",
                                                            ),
                                                            children: [
                                                              Text(
                                                                S
                                                                    .of(context)
                                                                    .listeningSpeakNow,
                                                                style: TextStyle(
                                                                  fontSize: 14,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                  color:
                                                                      ColorsManager.deepGold(
                                                                        context,
                                                                      ),
                                                                ),
                                                              ),
                                                              const SizedBox(
                                                                height: 6,
                                                              ),
                                                              Row(
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .center,
                                                                children: List.generate(
                                                                  5,
                                                                  (
                                                                    index,
                                                                  ) => Padding(
                                                                    padding:
                                                                        const EdgeInsets.symmetric(
                                                                          horizontal:
                                                                              3,
                                                                        ),
                                                                    child: AnimatedContainer(
                                                                      duration: const Duration(
                                                                        milliseconds:
                                                                            300,
                                                                      ),
                                                                      curve: Curves
                                                                          .easeInOut,
                                                                      height:
                                                                          _isListening
                                                                          ? 10.0 +
                                                                                (index %
                                                                                        3) *
                                                                                    12
                                                                          : 8,
                                                                      width: 6,
                                                                      decoration: BoxDecoration(
                                                                        color: ColorsManager.deepGold(
                                                                          context,
                                                                        ),
                                                                        borderRadius:
                                                                            BorderRadius.circular(
                                                                              8,
                                                                            ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          )
                                                        : Text(
                                                            S
                                                                .of(context)
                                                                .tapMicrophoneToStart,
                                                            key: const ValueKey(
                                                              "idle_voice_text",
                                                            ),
                                                            style: TextStyle(
                                                              fontSize: 14,
                                                              color:
                                                                  Theme.of(
                                                                        context,
                                                                      )
                                                                      .textTheme
                                                                      .bodySmall
                                                                      ?.color,
                                                            ),
                                                          ),
                                                  ),
                                                  const SizedBox(height: 16),

                                                  // ✅ BUTTONS
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: AppTextButton(
                                                          // buttonHeight: 40.h,
                                                          // buttonWidth: 40.w,
                                                          backgroundColor:
                                                              ColorsManager.softGold(
                                                                context,
                                                              ),
                                                          buttonText: S
                                                              .of(context)
                                                              .clearFilters,
                                                          textStyle:
                                                              TextStyles.font16WhiteSemiBold(
                                                                context,
                                                              ),
                                                          onPressed: () {
                                                            context
                                                                .read<
                                                                  MotorZoneCubit
                                                                >()
                                                                .clearFilters();
                                                            setModalState(() {
                                                              _spokenText = S
                                                                  .of(context)
                                                                  .tapMicrophoneToStart;
                                                            });
                                                          },
                                                        ),
                                                      ),
                                                      const SizedBox(width: 4),
                                                      Expanded(
                                                        child:
                                                            BlocBuilder<
                                                              MotorZoneCubit,
                                                              MotorZoneState
                                                            >(
                                                              builder: (context, state) {
                                                                final updatedCubit =
                                                                    context
                                                                        .read<
                                                                          MotorZoneCubit
                                                                        >();

                                                                return AppTextButton(
                                                                  // buttonHeight:
                                                                  //     40.h,
                                                                  // buttonWidth:
                                                                  //     40.w,
                                                                  backgroundColor:
                                                                      Theme.of(
                                                                        context,
                                                                      ).primaryColor,
                                                                  buttonText: S
                                                                      .of(
                                                                        context,
                                                                      )
                                                                      .showResultsWithCount(
                                                                        updatedCubit.filteredPosts?.length ??
                                                                            0,
                                                                      ),
                                                                  textStyle:
                                                                      TextStyles.font16WhiteSemiBold(
                                                                        context,
                                                                      ),
                                                                  onPressed: () {
                                                                    setModalState(() {
                                                                      _spokenText = S
                                                                          .of(
                                                                            context,
                                                                          )
                                                                          .tapMicrophoneToStart;
                                                                    });
                                                                    Navigator.pop(
                                                                      context,
                                                                    );
                                                                  },
                                                                );
                                                              },
                                                            ),
                                                      ),
                                                    ],
                                                  ),
                                                  SizedBox(height: 24.h),
                                                ],
                                              ),
                                            );
                                          },
                                    ),
                                  );
                                },
                              );
                            },
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 4.w,
                                vertical: 2.h,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(height: 2.h),
                                  Image.asset(
                                    'assets/images/voice_search.png',
                                    height: 18.h,
                                    width: 18.w,
                                    color: ColorsManager.darkBlue(context),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    S.of(context).voiceLabel,
                                    style: labelStyle,
                                  ),
                                ],
                              ),
                            ),
                          ), // Filter
                          InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () async {
                              sortBusinessGate = ssortBusinessGate;
                              sortConditionMotor = ssortConditionMotor;
                              sortMiancat = widget.mainCategoryId;
                              sortSubcat = widget.subCategoryId;
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const FilterScreen(),
                                ),
                              );
                              if (result != null && result is List<Post>) {
                                cubit.applyFilterWithCustomList(
                                  type: ssortBusinessGate,
                                  condition: ssortConditionMotor,
                                  customPosts: result,
                                );
                              }
                            },
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 4.w,
                                vertical: 2.h,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Image.asset(
                                    Assets.imagesFilter,
                                    height: 24.h,
                                    width: 24.w,
                                    color: cubit.isFilterActive
                                        ? ColorsManager.deepGold(context)
                                        : ColorsManager.darkBlue(context),
                                  ),
                                  Text(
                                    S.of(context).filterLabel,
                                    style: cubit.isFilterActive
                                        ? activeLabelStyle
                                        : labelStyle,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // Search button — add before Compare in the actions Row
                          InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () {
                              showSearchSheet(
                                context: context,
                                businessGate: widget.subCategoryId == 16
                                    ? 'Rental'
                                    : ssortBusinessGate,
                                conditionMotor: ssortConditionMotor,
                                onResults: (posts) {
                                  cubit.applyFilterWithCustomList(
                                    type: ssortBusinessGate,
                                    condition: ssortConditionMotor,
                                    customPosts: posts,
                                  );
                                },
                              );
                            },
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 4.w,
                                vertical: 2.h,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Image.asset(
                                    'assets/images/search.png',
                                    height: 24.h,
                                    width: 18.w,
                                    color: ColorsManager.darkBlue(context),
                                  ),

                                  // Icon(
                                  //   Icons.search_rounded,
                                  //   size: 23.h,
                                  //   color: ColorsManager.darkBlue(context),
                                  // ),
                                  Text(S.of(context).search, style: labelStyle),
                                ],
                              ),
                            ),
                          ),
                          // Reset
                          InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () {
                              cubit.clearFilters();
                              cubit.loadPostsForCurrentCategory();
                            },
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 4.w,
                                vertical: 2.h,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Image.asset(
                                    'assets/images/resetf.png',
                                    height: 24.h,
                                    width: 24.w,
                                    color:
                                        (cubit.isFilterActive ||
                                            cubit.issortcoloractive)
                                        ? ColorsManager.deepGold(context)
                                        : ColorsManager.darkBlue(context),
                                  ),
                                  Text(
                                    S.of(context).resetLabel,
                                    style:
                                        (cubit.isFilterActive ||
                                            cubit.issortcoloractive)
                                        ? activeLabelStyle
                                        : labelStyle,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // Compare button
                          InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () =>
                                showCompareSheet(context, ssortBusinessGate),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 4.w,
                                vertical: 2.h,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Icon(
                                  //   Icons.compare_arrows_rounded,
                                  //   size: 24.h,
                                  //   color: ColorsManager.darkBlue(context),
                                  // ),
                                  Image.asset(
                                    'assets/images/compare.png',
                                    height: 24.h,
                                    width: 24.w,
                                    color: ColorsManager.darkBlue(context),
                                  ),

                                  Text(
                                    S.of(context).compareLabel,
                                    style: labelStyle,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // ✅ Grid View Toggle
                          InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () =>
                                setState(() => isGridView = !isGridView),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 4.w,
                                vertical: 2.h,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Icon(
                                  //   isGridView
                                  //       ? Icons.view_agenda_rounded
                                  //       : Icons.grid_view_rounded,
                                  //   size: 24.h,
                                  //   color: isGridView
                                  //       ? ColorsManager.deepGold(context)
                                  //       : ColorsManager.darkBlue(context),
                                  // ),
                                  Image.asset(
                                    'assets/images/grid.png',
                                    height: 24.h,
                                    width: 24.w,
                                    color: isGridView
                                        ? ColorsManager.deepGold(context)
                                        : ColorsManager.darkBlue(context),
                                  ),
                                  Text(
                                    S.of(context).grid,
                                    style: isGridView
                                        ? activeLabelStyle
                                        : labelStyle,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
            body: DefaultTabController(
              length: 2,
              child: state is PostsLoading
                  ? Center(child: const Loader())
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        SizedBox(height: 5.h),
                        MultiBlocProvider(
                          providers: [
                            BlocProvider.value(value: _storiesCubit),
                            BlocProvider.value(value: _reelsCubit),
                            BlocProvider.value(value: _todayMotorCubit),
                            BlocProvider(
                              create: (context) => LikeReelStoryCubit(),
                            ),
                          ],
                          child: ThresholdScrollToHide(
                            scrollController: cubit.scrollController,
                            height: isPortrait
                                ? (isTablet ? 180.h : 121.h)
                                : (isTablet ? 350.h : 280.h),
                            threshold: 100,
                            child: Container(
                              margin: EdgeInsets.zero,
                              padding: EdgeInsets.zero,
                              decoration: BoxDecoration(
                                color: ColorsManager.softGold(
                                  context,
                                ).withValues(alpha: 0.1),
                              ),
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 2.0.w,
                                  vertical: 0.0,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 0.0,
                                        horizontal: 10.0,
                                      ),
                                      child: Container(
                                        height: isPortrait
                                            ? (isTablet ? 30.h : 18.h)
                                            : (isTablet ? 100.h : 75.h),
                                        child: TabBar(
                                          controller: _storyTabController,
                                          labelColor: ColorsManager.deepGold(
                                            context,
                                          ),
                                          isScrollable: false,
                                          indicatorSize:
                                              TabBarIndicatorSize.label,
                                          indicatorPadding:
                                              const EdgeInsets.all(0),
                                          padding: const EdgeInsets.all(0),
                                          dividerColor: Colors.transparent,
                                          indicatorColor: Theme.of(
                                            context,
                                          ).textTheme.bodyLarge?.color,
                                          indicatorWeight: 0.2,
                                          unselectedLabelColor: Theme.of(
                                            context,
                                          ).textTheme.bodyLarge?.color,
                                          labelStyle: isTablet
                                              ? (isPortrait
                                                    ? TextStyles.font14BlackBold(
                                                        context,
                                                      ).copyWith(
                                                        fontSize: 12.sp,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      )
                                                    : TextStyles.font10BlackBold(
                                                        context,
                                                      ).copyWith(
                                                        fontSize: 9.sp,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ))
                                              : MediaQuery.of(
                                                      context,
                                                    ).size.width <=
                                                    360
                                              ? TextStyles.font12BlackBold(
                                                  context,
                                                ).copyWith(
                                                  fontSize: 10.5.sp,
                                                  fontWeight: FontWeight.w500,
                                                )
                                              : MediaQuery.of(
                                                      context,
                                                    ).size.width <=
                                                    390
                                              ? TextStyles.font13BlackBold(
                                                  context,
                                                ).copyWith(
                                                  fontSize: 11.5.sp,
                                                  fontWeight: FontWeight.w500,
                                                )
                                              : TextStyles.font15BlackBold(
                                                  context,
                                                ).copyWith(
                                                  fontSize: 13.sp,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          unselectedLabelStyle: isTablet
                                              ? (isPortrait
                                                    ? TextStyles.font14BlackBold(
                                                        context,
                                                      ).copyWith(
                                                        fontSize: 12.sp,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      )
                                                    : TextStyles.font10BlackBold(
                                                        context,
                                                      ).copyWith(
                                                        fontSize: 9.sp,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ))
                                              : MediaQuery.of(
                                                      context,
                                                    ).size.width <=
                                                    360
                                              ? TextStyles.font12BlackBold(
                                                  context,
                                                ).copyWith(
                                                  fontSize: 10.5.sp,
                                                  fontWeight: FontWeight.w500,
                                                )
                                              : MediaQuery.of(
                                                      context,
                                                    ).size.width <=
                                                    390
                                              ? TextStyles.font13BlackBold(
                                                  context,
                                                ).copyWith(
                                                  fontSize: 11.5.sp,
                                                  fontWeight: FontWeight.w500,
                                                )
                                              : TextStyles.font15BlackBold(
                                                  context,
                                                ).copyWith(
                                                  fontSize: 13.sp,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          tabs: [
                                            BlocBuilder<
                                              AllStoriesCubit,
                                              AllStoriesState
                                            >(
                                              builder: (context, state) {
                                                int count = 0;
                                                if (state is StoriesLoaded) {
                                                  count = state.stories.length;
                                                }
                                                return buildTabWithCounter(
                                                  S.of(context).flashs,
                                                  count,
                                                  isPortrait,
                                                  tabIndex: 0,
                                                  controller:
                                                      _storyTabController, // ✅
                                                );
                                              },
                                            ),
                                            BlocBuilder<
                                              TodayMotorCubit,
                                              TodayMotorStates
                                            >(
                                              builder: (context, state) {
                                                int count = 0;
                                                if (state is TodayMotorLoaded) {
                                                  count = state.posts.length;
                                                }
                                                return buildTabWithCounter(
                                                  S.of(context).turbos,
                                                  count,
                                                  isPortrait,
                                                  tabIndex: 1,
                                                  controller:
                                                      _storyTabController, // ✅
                                                );
                                              },
                                            ),
                                            BlocBuilder<
                                              AllReelsCubit,
                                              AllReelsState
                                            >(
                                              builder: (context, state) {
                                                int count = 0;
                                                if (state is ReelsLoaded) {
                                                  count = state.reels.length;
                                                }
                                                return buildTabWithCounter(
                                                  S.of(context).trends,
                                                  count,
                                                  isPortrait,
                                                  tabIndex: 2,
                                                  controller:
                                                      _storyTabController, // ✅
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      height: isPortrait
                                          ? (isTablet ? 140.h : 102.h)
                                          : (isTablet ? 240.h : 200.h),
                                      child: TabBarView(
                                        controller: _storyTabController,
                                        children: [
                                          Row(
                                            children: [
                                              Padding(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 4.0.w,
                                                  vertical: 5.h,
                                                ),
                                                child: RotatedBox(
                                                  quarterTurns: 3,
                                                  child: Row(
                                                    children: [
                                                      const Spacer(),
                                                      InkWell(
                                                        onTap: () {
                                                          _requireLoginOrRun(() {
                                                            Navigator.pushNamed(
                                                              context,
                                                              Routes
                                                                  .getAllStories,
                                                              arguments: {
                                                                'subcatid': widget
                                                                    .subCategoryId,
                                                                'userid': uId,
                                                                'businessGate':
                                                                    _storiesGate ??
                                                                    '',
                                                              },
                                                            );
                                                          });
                                                        },
                                                        child: Container(
                                                          decoration: BoxDecoration(
                                                            gradient:
                                                                GradientsManager.mainGoldGradient(
                                                                  context,
                                                                ),
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  8,
                                                                ),
                                                            boxShadow: [
                                                              BoxShadow(
                                                                color:
                                                                    ColorsManager.deepGold(
                                                                      context,
                                                                    ).withValues(
                                                                      alpha:
                                                                          0.3,
                                                                    ),
                                                                spreadRadius: 2,
                                                                blurRadius: 4,
                                                                offset:
                                                                    const Offset(
                                                                      0,
                                                                      0,
                                                                    ),
                                                              ),
                                                            ],
                                                          ),
                                                          padding:
                                                              const EdgeInsets.symmetric(
                                                                horizontal: 12,
                                                                vertical: 4,
                                                              ),
                                                          child: Text(
                                                            S
                                                                .of(context)
                                                                .seeAllFlashs,
                                                            style: TextStyle(
                                                              fontSize:
                                                                  isPortrait
                                                                  ? 10.sp
                                                                  : 5.sp,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              color:
                                                                  Theme.of(
                                                                        context,
                                                                      )
                                                                      .textTheme
                                                                      .bodyLarge
                                                                      ?.color,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      const Spacer(),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                child:
                                                    BlocBuilder<
                                                      AllStoriesCubit,
                                                      AllStoriesState
                                                    >(
                                                      builder: (context, state) {
                                                        if (state
                                                            is StoriesLoading) {
                                                          return const Center(
                                                            child:
                                                                CupertinoActivityIndicator(),
                                                          );
                                                        } else if (state
                                                            is StoriesLoaded) {
                                                          return ListView.builder(
                                                            key: PageStorageKey(
                                                              'flashs_$_topSectionStorageKey',
                                                            ),
                                                            physics:
                                                                const BouncingScrollPhysics(),
                                                            scrollDirection:
                                                                Axis.horizontal,
                                                            itemCount: state
                                                                .stories
                                                                .length,
                                                            itemBuilder: (context, index) {
                                                              final story = state
                                                                  .stories[index];
                                                              return Padding(
                                                                padding:
                                                                    EdgeInsets.symmetric(
                                                                      horizontal:
                                                                          5.0.w,
                                                                      vertical:
                                                                          1.0.h,
                                                                    ),
                                                                child: Container(
                                                                  height: 70.h,
                                                                  width: 80.w,
                                                                  decoration: BoxDecoration(
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                          20.0,
                                                                        ),
                                                                  ),
                                                                  child: _buildStoryCard(
                                                                    context,
                                                                    story,
                                                                    state
                                                                        .stories,
                                                                    index,
                                                                  ),
                                                                ),
                                                              );
                                                            },
                                                          );
                                                        } else if (state
                                                            is StoriesError) {
                                                          return Center(
                                                            child: Text(
                                                              S
                                                                  .of(context)
                                                                  .errorWithMessage(
                                                                    state
                                                                        .message,
                                                                  ),
                                                            ),
                                                          );
                                                        } else {
                                                          return const SizedBox.shrink();
                                                        }
                                                      },
                                                    ),
                                              ),
                                            ],
                                          ),
                                          Row(
                                            children: [
                                              Padding(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 4.0.w,
                                                  vertical: 8.h,
                                                ),
                                                child: InkWell(
                                                  onTap: () => _requireLoginOrRun(
                                                    () =>
                                                        _navigateToAllTodayMotors(
                                                          context,
                                                        ),
                                                  ),
                                                  child: RotatedBox(
                                                    quarterTurns: 3,
                                                    child: Row(
                                                      children: [
                                                        const Spacer(),
                                                        Container(
                                                          decoration: BoxDecoration(
                                                            gradient:
                                                                GradientsManager.mainGoldGradient(
                                                                  context,
                                                                ),
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  8,
                                                                ),
                                                            boxShadow: [
                                                              BoxShadow(
                                                                color:
                                                                    ColorsManager.deepGold(
                                                                      context,
                                                                    ).withValues(
                                                                      alpha:
                                                                          0.3,
                                                                    ),
                                                                spreadRadius: 2,
                                                                blurRadius: 4,
                                                                offset:
                                                                    const Offset(
                                                                      0,
                                                                      0,
                                                                    ),
                                                              ),
                                                            ],
                                                          ),
                                                          padding:
                                                              const EdgeInsets.symmetric(
                                                                horizontal: 12,
                                                                vertical: 4,
                                                              ),
                                                          child: Text(
                                                            S
                                                                .of(context)
                                                                .seeAllTurbos,
                                                            style: TextStyle(
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              fontSize:
                                                                  isPortrait
                                                                  ? 9.sp
                                                                  : 4.sp,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              color:
                                                                  Theme.of(
                                                                        context,
                                                                      )
                                                                      .textTheme
                                                                      .bodyLarge
                                                                      ?.color,
                                                            ),
                                                          ),
                                                        ),
                                                        const Spacer(),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                child:
                                                    BlocBuilder<
                                                      TodayMotorCubit,
                                                      TodayMotorStates
                                                    >(
                                                      builder: (context, state) {
                                                        if (state
                                                            is TodayMotorLoaded) {
                                                          final screenWidth =
                                                              MediaQuery.of(
                                                                context,
                                                              ).size.width;
                                                          final cardHeight =
                                                              screenWidth *
                                                              (16 / 9);
                                                          final cardWidth =
                                                              screenWidth *
                                                              0.22;

                                                          return ListView.builder(
                                                            key: PageStorageKey(
                                                              'turbos_$_topSectionStorageKey',
                                                            ),
                                                            physics:
                                                                const BouncingScrollPhysics(),
                                                            scrollDirection:
                                                                Axis.horizontal,
                                                            itemCount: state
                                                                .posts
                                                                .length,
                                                            itemBuilder: (context, index) {
                                                              final reversedIndex =
                                                                  state
                                                                      .posts
                                                                      .length -
                                                                  1 -
                                                                  index;
                                                              return Padding(
                                                                padding:
                                                                    EdgeInsets.symmetric(
                                                                      horizontal:
                                                                          5.0.w,
                                                                      vertical:
                                                                          1.0.h,
                                                                    ),
                                                                child: SizedBox(
                                                                  height:
                                                                      cardHeight,
                                                                  width:
                                                                      cardWidth,
                                                                  child: buildMotorCardWithFixedSize(
                                                                    context,
                                                                    state
                                                                        .posts[reversedIndex],
                                                                    reversedIndex,
                                                                  ),
                                                                ),
                                                              );
                                                            },
                                                          );
                                                        } else {
                                                          return const Center(
                                                            child:
                                                                CupertinoActivityIndicator(),
                                                          );
                                                        }
                                                      },
                                                    ),
                                              ),
                                            ],
                                          ),
                                          Row(
                                            children: [
                                              Padding(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 4.0.w,
                                                  vertical: 4.h,
                                                ),
                                                child: RotatedBox(
                                                  quarterTurns: 3,
                                                  child: Row(
                                                    children: [
                                                      const Spacer(),
                                                      InkWell(
                                                        onTap: () {
                                                          _requireLoginOrRun(() {
                                                            Navigator.pushNamed(
                                                              context,
                                                              Routes
                                                                  .getAllReels,
                                                              arguments: {
                                                                'subcatid': widget
                                                                    .subCategoryId,
                                                                'userid': uId,
                                                                'businessGate':
                                                                    _reelsGate,
                                                              },
                                                            );
                                                          });
                                                        },
                                                        child: Container(
                                                          decoration: BoxDecoration(
                                                            gradient:
                                                                GradientsManager.mainGoldGradient(
                                                                  context,
                                                                ),
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  8,
                                                                ),
                                                            boxShadow: [
                                                              BoxShadow(
                                                                color:
                                                                    ColorsManager.deepGold(
                                                                      context,
                                                                    ).withValues(
                                                                      alpha:
                                                                          0.3,
                                                                    ),
                                                                spreadRadius: 2,
                                                                blurRadius: 4,
                                                                offset:
                                                                    const Offset(
                                                                      0,
                                                                      0,
                                                                    ),
                                                              ),
                                                            ],
                                                          ),
                                                          padding:
                                                              const EdgeInsets.symmetric(
                                                                horizontal: 12,
                                                                vertical: 4,
                                                              ),
                                                          child: Text(
                                                            S
                                                                .of(context)
                                                                .seeAllTrends,
                                                            style: TextStyle(
                                                              fontSize:
                                                                  isPortrait
                                                                  ? 10.sp
                                                                  : 5.sp,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              color:
                                                                  Theme.of(
                                                                        context,
                                                                      )
                                                                      .textTheme
                                                                      .bodyLarge
                                                                      ?.color,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      const Spacer(),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                child: BlocBuilder<AllReelsCubit, AllReelsState>(
                                                  builder: (context, state) {
                                                    if (state is ReelsLoading) {
                                                      return const Center(
                                                        child:
                                                            CupertinoActivityIndicator(),
                                                      );
                                                    } else if (state
                                                        is ReelsLoaded) {
                                                      return ListView.builder(
                                                        key: PageStorageKey(
                                                          'trends_$_topSectionStorageKey',
                                                        ),
                                                        physics:
                                                            const BouncingScrollPhysics(),
                                                        scrollDirection:
                                                            Axis.horizontal,
                                                        itemCount:
                                                            state.reels.length,
                                                        itemBuilder: (context, index) {
                                                          final reel = state
                                                              .reels[index];
                                                          return Padding(
                                                            padding:
                                                                EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      5.0.w,
                                                                  vertical:
                                                                      1.0.h,
                                                                ),
                                                            child: Container(
                                                              height: 70.h,
                                                              width: 80.w,
                                                              decoration:
                                                                  BoxDecoration(
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                          20.0,
                                                                        ),
                                                                  ),
                                                              child:
                                                                  _buildReelCard(
                                                                    context,
                                                                    reel,
                                                                    state.reels,
                                                                    index,
                                                                  ),
                                                            ),
                                                          );
                                                        },
                                                      );
                                                    } else if (state
                                                        is ReelsError) {
                                                      return Center(
                                                        child: Text(
                                                          S
                                                              .of(context)
                                                              .errorWithMessage(
                                                                state.message,
                                                              ),
                                                        ),
                                                      );
                                                    } else {
                                                      return const SizedBox.shrink();
                                                    }
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (widget.mainCategoryId != 2) ...[
                          Container(
                            color: Theme.of(context).scaffoldBackgroundColor,
                            width: double.infinity,
                            height: isPortrait
                                ? (isTablet ? 40.h : 25.h)
                                : (isTablet ? 100.h : 75.h),
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  top: 0.h,
                                  left: 1.0.w,
                                  right: 1.0.w,
                                ),
                                child: BlocBuilder<MotorZoneCubit, MotorZoneState>(
                                  builder: (context, state) {
                                    final cubit = MotorZoneCubit.get(context);
                                    return Container(
                                      height: isPortrait ? 25.h : 75.h,
                                      child: TabBar(
                                        onTap: (index) {
                                          setState(() {
                                            ssortBusinessGate = index == 0
                                                ? 'Sell'
                                                : 'Auction';
                                          });
                                          _updateMainTabs(index);
                                        },
                                        controller: _mainTabController,
                                        labelColor: Theme.of(
                                          context,
                                        ).textTheme.bodyLarge!.color,
                                        indicator: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          gradient:
                                              GradientsManager.mainGoldGradient(
                                                context,
                                              ),
                                        ),
                                        isScrollable: false,
                                        indicatorSize: TabBarIndicatorSize.tab,
                                        dividerColor: Colors.transparent,
                                        indicatorColor: Colors.transparent,
                                        unselectedLabelColor: Theme.of(
                                          context,
                                        ).textTheme.bodyLarge!.color,
                                        labelStyle: isTablet
                                            ? (isPortrait
                                                  ? TextStyles.font14BlackBold(
                                                      context,
                                                    )
                                                  : TextStyles.font10BlackBold(
                                                      context,
                                                    ))
                                            : MediaQuery.of(
                                                    context,
                                                  ).size.width <=
                                                  360
                                            ? TextStyles.font12BlackBold(
                                                context,
                                              )
                                            : MediaQuery.of(
                                                    context,
                                                  ).size.width <=
                                                  390
                                            ? TextStyles.font13BlackBold(
                                                context,
                                              )
                                            : TextStyles.font15BlackBold(
                                                context,
                                              ),
                                        unselectedLabelStyle: isTablet
                                            ? (isPortrait
                                                  ? TextStyles.font14BlackBold(
                                                      context,
                                                    )
                                                  : TextStyles.font10BlackBold(
                                                      context,
                                                    ))
                                            : MediaQuery.of(
                                                    context,
                                                  ).size.width <=
                                                  360
                                            ? TextStyles.font12BlackBold(
                                                context,
                                              )
                                            : MediaQuery.of(
                                                    context,
                                                  ).size.width <=
                                                  390
                                            ? TextStyles.font13BlackBold(
                                                context,
                                              )
                                            : TextStyles.font15BlackBold(
                                                context,
                                              ),
                                        tabs: [
                                          AnimatedBuilder(
                                            animation: _mainTabController!,
                                            builder: (context, _) {
                                              final isSelected =
                                                  _mainTabController!.index ==
                                                  0;
                                              return Tab(
                                                child: Container(
                                                  alignment: Alignment.center,
                                                  decoration: BoxDecoration(
                                                    color: isSelected
                                                        ? Colors.transparent
                                                        : ColorsManager.gray(
                                                            context,
                                                          ).withValues(
                                                            alpha: 0.35,
                                                          ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    S.of(context).sell,
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                          AnimatedBuilder(
                                            animation: _mainTabController!,
                                            builder: (context, _) {
                                              final isSelected =
                                                  _mainTabController!.index ==
                                                  1;
                                              return Tab(
                                                child: Container(
                                                  alignment: Alignment.center,
                                                  decoration: BoxDecoration(
                                                    color: isSelected
                                                        ? Colors.transparent
                                                        : ColorsManager.gray(
                                                            context,
                                                          ).withValues(
                                                            alpha: 0.35,
                                                          ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    S.of(context).auction,
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 5.h),
                          Expanded(
                            child: Container(
                              color: Theme.of(context).scaffoldBackgroundColor,
                              width: double.infinity,
                              child: TabBarView(
                                controller: _mainTabController,
                                physics: const NeverScrollableScrollPhysics(),
                                children: <Widget>[
                                  BlocBuilder<MotorZoneCubit, MotorZoneState>(
                                    builder: (context, state) {
                                      final cubit = MotorZoneCubit.get(context);
                                      return DefaultTabController(
                                        length: 3,
                                        child: Column(
                                          children: <Widget>[
                                            Container(
                                              height: isPortrait ? 22.h : 65.h,
                                              child: TabBar(
                                                labelStyle:
                                                    MediaQuery.of(
                                                          context,
                                                        ).size.width <=
                                                        360
                                                    ? TextStyles.font11_5BlackBold(
                                                        context,
                                                      ).copyWith(
                                                        fontSize: 10.sp,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      )
                                                    : MediaQuery.of(
                                                            context,
                                                          ).size.width <=
                                                          390
                                                    ? TextStyles.font12BlackBold(
                                                        context,
                                                      ).copyWith(
                                                        fontSize: 10.8.sp,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      )
                                                    : TextStyles.font13BlackBold(
                                                        context,
                                                      ).copyWith(
                                                        fontSize: 11.5.sp,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                unselectedLabelStyle:
                                                    MediaQuery.of(
                                                          context,
                                                        ).size.width <=
                                                        360
                                                    ? TextStyles.font11_5BlackBold(
                                                        context,
                                                      ).copyWith(
                                                        fontSize: 10.sp,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      )
                                                    : MediaQuery.of(
                                                            context,
                                                          ).size.width <=
                                                          390
                                                    ? TextStyles.font12BlackBold(
                                                        context,
                                                      ).copyWith(
                                                        fontSize: 10.8.sp,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      )
                                                    : TextStyles.font13BlackBold(
                                                        context,
                                                      ).copyWith(
                                                        fontSize: 11.5.sp,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                controller: _sellTabController,
                                                onTap: (index) {
                                                  if (ssortBusinessGate ==
                                                      'Sell') {
                                                    setState(() {
                                                      ssortConditionMotor =
                                                          index == 0
                                                          ? 'New'
                                                          : index == 1
                                                          ? 'Damage'
                                                          : 'Used';
                                                      sortSellIndex = index;
                                                    });
                                                    _updateSortingLogic(index);
                                                  }
                                                },
                                                tabs: ['New', 'Damage', 'Used']
                                                    .map((condition) {
                                                      final count = cubit
                                                          .getPostsToShow(
                                                            'Sell',
                                                            condition,
                                                          )
                                                          .length;
                                                      final conditionLabel =
                                                          condition == 'New'
                                                          ? S
                                                                .of(context)
                                                                .conditionNew
                                                          : condition ==
                                                                'Damage'
                                                          ? S
                                                                .of(context)
                                                                .conditionDamage
                                                          : S
                                                                .of(context)
                                                                .conditionUsed;
                                                      return Tab(
                                                        child: Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            Text(
                                                              conditionLabel,
                                                            ),
                                                            const SizedBox(
                                                              width: 4,
                                                            ),
                                                            Text(
                                                              "",
                                                              style:
                                                                  TextStyles.font12BlackBold(
                                                                    context,
                                                                  ),
                                                            ),
                                                          ],
                                                        ),
                                                      );
                                                    })
                                                    .toList(),
                                              ),
                                            ),
                                            Expanded(
                                              child: TabBarView(
                                                controller: _sellTabController,
                                                children:
                                                    [
                                                      'New',
                                                      'Damage',
                                                      'Used',
                                                    ].map((condition) {
                                                      return PostsListView(
                                                        businessGate: 'Sell',
                                                        conditionMotor:
                                                            condition,
                                                        subCategoryId: widget
                                                            .subCategoryId,
                                                        currentIndex:
                                                            currentIndex,
                                                        onIndexChanged: (i) =>
                                                            setState(
                                                              () =>
                                                                  currentIndex =
                                                                      i,
                                                            ),
                                                        updateCurrentIndex:
                                                            (i) => setState(
                                                              () =>
                                                                  currentIndex =
                                                                      i,
                                                            ),
                                                        onViewed: onPostViewed,
                                                        isGridView: isGridView,
                                                      );
                                                    }).toList(),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                  BlocBuilder<MotorZoneCubit, MotorZoneState>(
                                    builder: (context, state) {
                                      final cubit = MotorZoneCubit.get(context);
                                      return DefaultTabController(
                                        length: 2,
                                        child: Column(
                                          children: [
                                            Container(
                                              height: 20.h,
                                              child: TabBar(
                                                labelStyle:
                                                    MediaQuery.of(
                                                          context,
                                                        ).size.width <=
                                                        360
                                                    ? TextStyles.font11_5BlackBold(
                                                        context,
                                                      ).copyWith(
                                                        fontSize: 11.sp,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      )
                                                    : MediaQuery.of(
                                                            context,
                                                          ).size.width <=
                                                          390
                                                    ? TextStyles.font12BlackBold(
                                                        context,
                                                      ).copyWith(
                                                        fontSize: 11.5.sp,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      )
                                                    : TextStyles.font13BlackBold(
                                                        context,
                                                      ).copyWith(
                                                        fontSize: 12.5.sp,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                unselectedLabelStyle:
                                                    MediaQuery.of(
                                                          context,
                                                        ).size.width <=
                                                        360
                                                    ? TextStyles.font11_5BlackBold(
                                                        context,
                                                      ).copyWith(
                                                        fontSize: 11.sp,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      )
                                                    : MediaQuery.of(
                                                            context,
                                                          ).size.width <=
                                                          390
                                                    ? TextStyles.font12BlackBold(
                                                        context,
                                                      ).copyWith(
                                                        fontSize: 11.5.sp,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      )
                                                    : TextStyles.font13BlackBold(
                                                        context,
                                                      ).copyWith(
                                                        fontSize: 12.5.sp,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                controller:
                                                    _auctionTabController,
                                                onTap: _updateAuctionTabs,
                                                labelColor:
                                                    ColorsManager.deepGold(
                                                      context,
                                                    ),
                                                isScrollable: false,
                                                indicatorSize:
                                                    TabBarIndicatorSize.label,
                                                dividerColor:
                                                    Colors.transparent,
                                                indicatorColor: Theme.of(
                                                  context,
                                                ).textTheme.bodyLarge!.color,
                                                indicatorWeight: 0.2,
                                                unselectedLabelColor: Theme.of(
                                                  context,
                                                ).textTheme.bodyLarge!.color,
                                                tabs: ['Damage', 'Used'].map((
                                                  condition,
                                                ) {
                                                  final count = cubit
                                                      .getPostsToShow(
                                                        'Auction',
                                                        condition,
                                                      )
                                                      .length;
                                                  final conditionLabel =
                                                      condition == 'Damage'
                                                      ? S
                                                            .of(context)
                                                            .conditionDamage
                                                      : S
                                                            .of(context)
                                                            .conditionUsed;
                                                  return Tab(
                                                    child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Text(conditionLabel),
                                                        SizedBox(width: 4),
                                                      ],
                                                    ),
                                                  );
                                                }).toList(),
                                              ),
                                            ),
                                            Expanded(
                                              child: TabBarView(
                                                controller:
                                                    _auctionTabController,
                                                children: ['Damage', 'Used']
                                                    .map((condition) {
                                                      return PostsListView(
                                                        businessGate: 'Auction',
                                                        conditionMotor:
                                                            condition,
                                                        subCategoryId: widget
                                                            .subCategoryId,
                                                        currentIndex:
                                                            currentIndex,
                                                        onIndexChanged: (i) =>
                                                            setState(
                                                              () =>
                                                                  currentIndex =
                                                                      i,
                                                            ),
                                                        updateCurrentIndex:
                                                            (i) => setState(
                                                              () =>
                                                                  currentIndex =
                                                                      i,
                                                            ),
                                                        onViewed: onPostViewed,
                                                        isGridView: isGridView,
                                                      );
                                                    })
                                                    .toList(),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ] else ...[
                          Expanded(child: buildDefaultSellContent(context)),
                        ],
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }

  Widget buildDefaultSellContent(BuildContext context) {
    return PostsListView(
      businessGate: ssortBusinessGate,
      conditionMotor: ssortConditionMotor,
      subCategoryId: widget.subCategoryId,
      currentIndex: currentIndex,
      onIndexChanged: (i) => setState(() => currentIndex = i),
      updateCurrentIndex: (i) => setState(() => currentIndex = i),
      onViewed: onPostViewed,
      isGridView: isGridView,
    );
  }

  void _navigateToAllTodayMotors(
    BuildContext context, {
    int? index,
    int? postId,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return BlocProvider.value(
            value: TodayMotorCubit.get(context),
            child: TodayMotorsScreen(
              subcatid: _todayMotorSubCatId, // ← كان widget.subCategoryId
              userid: uId!,
              businessGate: _todayMotorGate, // ← كان _topSectionGate
              initialPostId: postId ?? (index != null ? index : null),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStoryCard(
    BuildContext context,
    Story story,
    List<Story> stories,
    int index,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardHeight = screenWidth * (16 / 9);

    return SizedBox(
      height: cardHeight,
      width: screenWidth,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: Stack(
          children: [
            Positioned.fill(
              child: _buildStoryMedia(context, story, stories, index),
            ),
            Positioned(
              bottom: 5,
              left: 10,
              right: 10,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ReusableBorderedImage(
                    imageUrl:
                        "${ApiConstants.imageApi}${story.user.imageCover}",
                    size: 25,
                    iccard: true,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Text(
                        story.user.userName,
                        style: TextStyles.font12White(context).copyWith(
                          shadows: [
                            Shadow(
                              color: Colors.black.withValues(alpha: 0.8),
                              blurRadius: 6,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.visible,
                        softWrap: false,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStoryMedia(
    BuildContext context,
    Story story,
    List<Story> stories,
    int index,
  ) {
    final hasImage =
        story.story.storyPaths != null && story.story.storyPaths!.isNotEmpty;

    return GestureDetector(
      onTap: () {
        _requireLoginOrRun(() {
          Navigator.pushNamed(
            context,
            Routes.getAllStories,
            arguments: {
              'subcatid': widget.subCategoryId,
              'userid': uId,
              // 'businessGate': _storiesGate,
              'businessGate': _storiesGate ?? '',
              // 'initialStoryId': story.story.storyId,
              'initialStoryIndex': index,
              'initialStoryId': story.story.storyId,
            },
          );
        });
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: hasImage
            ? CachedNetworkImage(
                imageUrl:
                    "${ApiConstants.imageApi}${story.story.storyPaths![0]}",
                height: 300.h,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (context, url) =>
                    const Center(child: CupertinoActivityIndicator()),
                errorWidget: (context, url, error) =>
                    const Icon(Icons.error, color: Colors.red),
              )
            : Container(
                height: 300.h,
                width: double.infinity,
                color: Colors.grey,
                child: const Center(
                  child: Icon(
                    Icons.broken_image,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
              ),
      ),
    );
  }

  Widget buildMotorCardWithFixedSize(
    BuildContext context,
    Post post,
    int index,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardHeight = screenWidth * (16 / 9);
    final cardWidth = screenWidth * 0.27;

    return GestureDetector(
      onTap: () => _requireLoginOrRun(
        () => _navigateToAllTodayMotors(context, postId: post.post?.id),
      ),
      child: SizedBox(
        height: cardHeight,
        width: cardWidth,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(7),
          child: Stack(
            children: [
              Positioned.fill(
                child: CachedNetworkImage(
                  imageUrl:
                      "${ApiConstants.imageApi}${post.post?.images?.first ?? ''}",
                  fit: BoxFit.cover,
                  placeholder: (context, url) =>
                      const Center(child: CircularProgressIndicator()),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey,
                    child: const Center(
                      child: Icon(
                        Icons.broken_image,
                        size: 40,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 4.w,
                    vertical: 1.5.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.directions_car,
                        size: 10.sp,
                        color: Colors.white,
                      ),
                      SizedBox(width: 3.w),
                      Text(
                        post.post?.carMake ?? S.of(context).motor,
                        style: TextStyle(color: Colors.white, fontSize: 9.sp),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 5,
                left: 10,
                right: 10,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ReusableBorderedImage(
                      imageUrl:
                          "${ApiConstants.imageApi}${post.user?.imageLogo ?? ''}",
                      size: 25,
                      iccard: true,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Text(
                          post.user?.userName ?? '',
                          style: TextStyles.font12White(context).copyWith(
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.8),
                                blurRadius: 6,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.visible,
                          softWrap: false,
                        ),
                      ),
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

  Widget _buildReelCard(
    BuildContext context,
    Reel reel,
    List<Reel> reels,
    int index,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardHeight = screenWidth * (16 / 9);

    return SizedBox(
      height: cardHeight,
      width: screenWidth,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: Stack(
          children: [
            Positioned.fill(
              child: _buildReelMedia(context, reel, reels, index),
            ),
            Positioned(
              bottom: 5,
              left: 10,
              right: 10,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ReusableBorderedImage(
                    imageUrl: "${ApiConstants.imageApi}${reel.user.imageCover}",
                    size: 25,
                    iccard: true,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Text(
                        reel.user.userName,
                        style: TextStyles.font12White(context).copyWith(
                          shadows: [
                            Shadow(
                              color: Colors.black.withValues(alpha: 0.8),
                              blurRadius: 6,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.visible,
                        softWrap: false,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReelMedia(
    BuildContext context,
    Reel reel,
    List<Reel> reels,
    int index,
  ) {
    String reelsPath = reel.reel.reelsPath;
    if (reelsPath.startsWith('/')) {
      reelsPath = reelsPath.substring(1);
    }

    final Uri videoUri = Uri.parse("${ApiConstants.imageApi}$reelsPath");
    final String videoUrl = videoUri.toString();
    return ReelThumbnailView(
      videoUrl: videoUrl,
      onTap: () {
        _requireLoginOrRun(() {
          Navigator.pushNamed(
            context,
            Routes.fullScreenMediaScreenReels,
            arguments: {
              'allReels': reels,
              'userid': uId!,
              'initialIndex': index,
              'isprofile': false,
              'subcat': widget.subCategoryId,
            },
          );
        });
      },
    );
  }

  Future<Uint8List?> getThumbnail(String videoUrl) async {
    try {
      final thumb = await VideoThumbnail.thumbnailData(
        video: videoUrl,
        imageFormat: ImageFormat.JPEG,
        maxWidth: 300,
        maxHeight: 400,
        quality: 75,
      );
      return thumb;
    } catch (e, stackTrace) {
      return null;
    }
  }

  TextStyle _getResponsiveTextStyle(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width <= 360) return const TextStyle(fontSize: 12);
    if (width <= 390) return const TextStyle(fontSize: 13);
    return const TextStyle(fontSize: 15);
  }
}

class ReelThumbnailView extends StatefulWidget {
  final String videoUrl;
  final VoidCallback onTap;

  const ReelThumbnailView({
    super.key,
    required this.videoUrl,
    required this.onTap,
  });

  @override
  State<ReelThumbnailView> createState() => _ReelThumbnailViewState();
}

// final Map<String, Future<Uint8List?>> _reelThumbnailCache = {};

class _ReelThumbnailViewState extends State<ReelThumbnailView>
    with AutomaticKeepAliveClientMixin {
  late Future<Uint8List?> _thumbnailFuture;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _thumbnailFuture = getThumbnail(widget.videoUrl);
  }

  @override
  void didUpdateWidget(covariant ReelThumbnailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl != widget.videoUrl) {
      _thumbnailFuture = getThumbnail(widget.videoUrl);
    }
  }

  // Future<Uint8List?> getThumbnail(String videoUrl) async {
  //   try {
  //     if (!_reelThumbnailCache.containsKey(videoUrl) &&
  //         _reelThumbnailCache.length >= 20) {
  //       _reelThumbnailCache.remove(_reelThumbnailCache.keys.first);
  //     }

  //     return await _reelThumbnailCache.putIfAbsent(videoUrl, () async {
  //       return await VideoThumbnail.thumbnailData(
  //         video: videoUrl,
  //         imageFormat: ImageFormat.JPEG,
  //         maxWidth: 300,
  //         maxHeight: 400,
  //         quality: 75,
  //       );
  //     });
  //   } catch (_) {
  //     return null;
  //   }
  // }

  Future<Uint8List?> getThumbnail(String videoUrl) async {
    return ThumbnailCacheService.getThumbnail(videoUrl);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return FutureBuilder<Uint8List?>(
      future: _thumbnailFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            color: Colors.black,
            child: const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data == null) {
          return const Center(
            child: Icon(
              Icons.image_not_supported_outlined,
              color: Colors.white,
              size: 40,
            ),
          );
        }

        return GestureDetector(
          onTap: widget.onTap,
          child: Image.memory(
            snapshot.data!,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
        );
      },
    );
  }
}

class PostsListView extends StatelessWidget {
  final Function(int) onIndexChanged;
  final int currentIndex;
  final void Function(int) updateCurrentIndex;
  final Function(String postId)? onViewed;
  final String businessGate;
  final String conditionMotor;
  final int? subCategoryId;
  final bool isGridView;

  const PostsListView({
    Key? key,
    required this.onIndexChanged,
    required this.currentIndex,
    required this.updateCurrentIndex,
    this.onViewed,
    required this.businessGate,
    required this.conditionMotor,
    this.subCategoryId,
    this.isGridView = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MotorZoneCubit, MotorZoneState>(
      builder: (context, state) {
        final cubit = MotorZoneCubit.get(context);
        final postsToShow = subCategoryId == 16
            ? cubit.getAllRentalPosts()
            : cubit.getPostsToShow(businessGate, conditionMotor);

        if (state is MotorZoneGetAllPostsLoadingState && postsToShow.isEmpty) {
          return const Loader();
        }

        // if (isGridView) {
        //   return postsToShow.isEmpty
        //       ? const SizedBox.shrink()
        //       : GridView.builder(
        //           padding: EdgeInsets.all(8.w),
        //           controller: cubit.scrollController,
        //           physics: const BouncingScrollPhysics(),
        //           gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        //             crossAxisCount: 2,
        //             crossAxisSpacing: 8.w,
        //             mainAxisSpacing: 8.h,
        //             childAspectRatio: 0.78,
        //           ),
        //           itemCount: postsToShow.length,
        //           itemBuilder: (context, index) {
        //             return GridPostCard(
        //               postModel: postsToShow[index],
        //               onTap: () => showFullPostOverlay(
        //                 context,
        //                 posts: postsToShow,
        //                 initialIndex: index,
        //               ),
        //             );
        //           },
        //         );
        // }
        if (isGridView) {
          if (postsToShow.isEmpty) return const SizedBox.shrink();

          return NotificationListener<ScrollNotification>(
            onNotification: (ScrollNotification scrollInfo) {
              if (scrollInfo.metrics.pixels >=
                  scrollInfo.metrics.maxScrollExtent * 0.8) {
                if (cubit.hasMorePosts(businessGate, conditionMotor) &&
                    !cubit.isLoadingMore) {
                  cubit.loadMorePosts(businessGate, conditionMotor);
                }
              }
              return false;
            },
            child: GridView.builder(
              padding: EdgeInsets.all(8.w),
              // controller: cubit.scrollController,
              controller: cubit.scrollControllerFor(
                businessGate,
                conditionMotor,
              ),

              physics: const BouncingScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8.w,
                mainAxisSpacing: 8.h,
                childAspectRatio: 0.78,
              ),
              itemCount: postsToShow.length,
              itemBuilder: (context, index) {
                final post = postsToShow[index];
                return VisibilityDetector(
                  // FIX: grid cards report their own index the same way
                  // PostView does in list mode — no more pixel-height guess.
                  key: Key('grid-post-${post.post?.id ?? index}'),
                  onVisibilityChanged: (info) {
                    if (info.visibleFraction > 0.6) {
                      onIndexChanged(index);
                    }
                  },
                  child: GridPostCard(
                    postModel: post,
                    onTap: () => showFullPostOverlay(
                      context,
                      posts: postsToShow,
                      initialIndex: index,
                    ),
                  ),
                );
              },
            ),
          );
        }

        return CustomRefreshIndicator(
          onRefresh: () async {
            await cubit.refreshPosts();
          },
          builder: (context, child, controller) {
            return Stack(
              alignment: Alignment.topCenter,
              children: [
                if (controller.value > 0)
                  Positioned(
                    top: 20,
                    child: Transform.rotate(
                      angle: controller.value * 6.3,
                      child: Image.asset(
                        'assets/images/Refresh  png (1).png',
                        width: 45,
                        height: 45,
                      ),
                    ),
                  ),
                Transform.translate(
                  offset: Offset(0, controller.value * 80),
                  child: child,
                ),
              ],
            );
          },
          child: postsToShow.isEmpty
              ? const SizedBox.shrink()
              : NotificationListener<ScrollNotification>(
                  onNotification: (ScrollNotification scrollInfo) {
                    if (scrollInfo.metrics.pixels >=
                        scrollInfo.metrics.maxScrollExtent * 0.8) {
                      if (cubit.hasMorePosts(businessGate, conditionMotor) &&
                          !cubit.isLoadingMore) {
                        cubit.loadMorePosts(businessGate, conditionMotor);
                      }
                    }
                    return false;
                  },
                  child: ListView.separated(
                    separatorBuilder: (context, index) {
                      return Container(
                        height: 12.0,
                        color: ColorsManager.lightGray(context),
                      );
                    },
                    scrollCacheExtent: ScrollCacheExtent.pixels(250),
                    // controller: cubit.scrollController,
                    controller: cubit.scrollControllerFor(
                      businessGate,
                      conditionMotor,
                    ),
                    addAutomaticKeepAlives: false,
                    physics: const BouncingScrollPhysics(),
                    itemCount:
                        postsToShow.length + (cubit.isLoadingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == postsToShow.length && cubit.isLoadingMore) {
                        return const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(
                            child: CupertinoActivityIndicator(
                              color: Colors.white,
                            ),
                          ),
                        );
                      }

                      if (index >= postsToShow.length) {
                        return const SizedBox.shrink();
                      }

                      return BlocProvider(
                        create: (_) => PostThumbnailCubit(dio),
                        child: PostView(
                          index: index,
                          listLenth: postsToShow.length,
                          postModel: postsToShow[index],
                          postsToShow: postsToShow,
                          onIndexChanged: onIndexChanged,
                          onViewed: onViewed,
                        ),
                      );
                    },
                  ),
                ),
        );
      },
    );
  }
}

extension ListPostExtension on List<Post>? {
  bool get isEmptyOrNull => this == null || this!.isEmpty;
}
